# Small neural networks on the ESP32 (`tensor.conv2d`)

Everything we know about [toitlang/toit#3741](https://github.com/toitlang/toit/pull/3741), and the PRs on top of it, as of 2026-12-26. It is meant to be merged, if Toit should be able to run small neural networks at all (Q21 in [`FLORIAN.md`](../FLORIAN.md)).

The support has two parts:

| Part | Where | What it does |
|---|---|---|
| `tensor.conv2d` | the PR | Computes rows of a quantized (8-bit) 2D convolution, full or depthwise. It knows nothing about networks. |
| `Network` | the library `packages/gestures` of close2/entrance-sensors (private so far), written in Toit | Reads a model, decides which rows of which layer to compute when, and interprets the result. |

The first user recognizes 12 hand signs in the pictures of an ESP32-CAM (160x120, grayscale), with a network of 18 layers and 12.4 million multiplications per picture.

The second user is close2/home-mic: it listens for a wake word with the published models of the microWakeWord project, which were made for TensorFlow Lite.

## The PRs

| PR | What |
|---|---|
| [#3741](https://github.com/toitlang/toit/pull/3741) | the primitive. On 2026-12-26 it became compatible with TensorFlow Lite: signed values, zero points, kernels that aren't square, different strides, dilation. **The arguments changed**, so close2/entrance-sensors has to change its library and export its model again. |
| [#3819](https://github.com/toitlang/toit/pull/3819) | a benchmark with the layers of both networks |
| [#3817](https://github.com/toitlang/toit/pull/3817) | uses ESP-NN, if `TOIT_TENSOR_ESP_NN` is on |
| [#3818](https://github.com/toitlang/toit/pull/3818) | uses the second core, if `TOIT_TENSOR_TWO_CORES` is on |
| [#3820](https://github.com/toitlang/toit/pull/3820) | `ByteArray.external` with `--internal` and `--alignment` |

Times on an ESP32-D0WD-V3 (revision 3.1, 240 MHz, no PSRAM) in µs:

| Layer | MAC16 (#3741) | two cores (#3818) | ESP-NN (#3817) |
|---|---|---|---|
| dense 64 → 64 | 214 | the same | 116 |
| depthwise 23x1, 64 channels | 368 | the same | 151 |
| depthwise 3x3, 16 channels | 1589 | 864 | 412 |
| 1x1, 16 → 32 | 2759 | 1454 | 722 |
| 1x1, 64 → 64 | 4769 | 2657 | 2034 |

On the original ESP32, ESP-NN and the second core exclude each other. The network for the hand signs should therefore gain more from ESP-NN; that isn't measured yet.

The wake word also needs changes outside of the tensors: rounding in the Fourier transform of `TOIT_AUDIO_EXTRA` (toitlang/toit#3828), and three audio primitives (toitlang/toit#3831). With them, a node with one microphone uses 60% of the time (measured on an ESP32 without PSRAM), instead of more than there is. For combining several nodes, toitlang/toit#3830 has the time of I2S data, and toitlang/toit#3829 the one of the Wi-Fi access point. toitlang/toit#3836 adds microphones with a PDM output. The branch `home-mic/firmware` of close2/toit has everything.

## Design decisions

| Decision | Why |
|---|---|
| One primitive, no framework in the VM | The inner loop is the only part that is too slow in Toit. Formats and kinds of layers change often, and belong in packages. |
| Off by default (`TOIT_TENSOR`), like `TOIT_AUDIO` | Most firmware doesn't run a network. The code is 5.2 KB on the ESP32. |
| No state: a call gets tensors, weights and parameters | No resource, and no allocation in the VM. |
| A call computes some rows, and the tensors can be ring buffers of lines | A network never needs a whole tensor in memory. On an ESP32 that decides between internal memory and PSRAM, see below. |
| Working memory comes from the caller | An allocation of a few KB of internal memory took 15,000 cycles per call. |
| MAC16 assembly for the original ESP32, portable C++ for everything else | The MAC16 unit multiplies, adds and loads the next values in one instruction. |

## Numbers

Measured on an AI-Thinker ESP32-CAM (ESP32-D0WD-V3, revision 3.1, 240 MHz, 4 MB PSRAM at 40 MHz, flash in DIO mode at 40 MHz).

| What | Cost |
|---|---|
| A multiplication, tensors in internal memory | 2.2 cycles |
| Every output value, on top of that | about 30 cycles |
| A depthwise 3x3 output value | about 84 cycles |
| A byte of PSRAM that isn't in the cache | about 20 cycles to read, 40 to write |
| A byte of flash that isn't in the cache | about 31 cycles |
| A call from Toit | about 20 to 40 µs |

The cache for PSRAM and flash together is 32 KB, and the code needs it too. So memory matters more than arithmetic:

| Version of the network | Time per picture |
|---|---|
| Portable C++, whole tensors in PSRAM | about 500 ms |
| MAC16, whole tensors in PSRAM, scratch memory from `malloc` | 343 ms |
| MAC16, a few rows at a time through ring buffers in internal memory (72 KB) | 240 ms |
| The same while the camera runs | 290 ms |

In the 240 ms, about 130 ms are multiplications of the full convolutions, 45 ms the depthwise ones, 25 ms reading the weights from the flash, and the rest are the calls and copies.

What made the difference:

- **Tensors in internal memory.** Byte arrays up to about 4 KB are in the Toit heap, which is in PSRAM in a firmware with PSRAM. `ByteArray.external` gets internal memory, if the size is below 16 KB and there is some left.
- **Few calls for layers with many weights.** Every call reads its weights from the flash again. The last layers have small tensors and 90% of the weights, so each of them runs in one call.
- **The order of the calls is computed once.** Deciding it for every picture in Toit took 19 ms.

## What was tested

- **On the host:** 300 random convolutions against a simple implementation in Toit, as a whole and in pieces through ring buffers, and the checks of the arguments (`tests/tensor-test.toit` in the PR).
- **On the ESP32:** the same, which runs the MAC16 code, and the network of 18 layers computed once as whole tensors and once through ring buffers of three sizes. The results are identical byte for byte. This ran on `pending/all` with the PR on top, not on the PR branch.
- **In use:** the entrance sensor of close2/entrance-sensors runs it since 2026-12-25.

## What is missing

- **ESP32-S3 and ESP32-C3:** the firmware builds. The test passes on an emulated ESP32-C3, but nothing ran on real chips yet. The S3 should gain the most, from the vector instructions in ESP-NN.
- **QEMU:** the emulated ESP32 and ESP32-S3 give wrong results with the MAC16 code (`mula.*.ldinc`). The same image is right on a real ESP32. So don't test this code in QEMU.
- **Faster flash:** in QIO mode at 80 MHz the weights would cost a quarter. That needs a new bootloader, so it can't be changed over the air.
- **A package:** `Network` is part of a private project. It should become a package of its own when the primitive is in a release.
- **The camera delivers 12 pictures per second in grayscale** at 160x120, and 50 as JPEG. The driver in `esp32-cam` divides the clock of the sensor by 4 for uncompressed formats on the original ESP32, like the driver of Espressif. We didn't try a smaller divider.

## Trying it

The PR branch is `tensor-conv2d` of `close2/toit`. It is in the list of `pending/all` (see [`assembling.md`](assembling.md)), but that branch wasn't assembled again since. Until then: `pending/all` at `76b651539` with the commit of the PR on top, and `CONFIG_TOIT_TENSOR=y` in the `sdkconfig.defaults` of the toolchain.
