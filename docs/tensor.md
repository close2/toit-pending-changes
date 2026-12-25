# Small neural networks on the ESP32 (`tensor.conv2d`)

Everything we know about [toitlang/toit#3741](https://github.com/toitlang/toit/pull/3741), as of 2026-12-25. It is meant to be merged, if Toit should be able to run small neural networks at all (Q21 in [`FLORIAN.md`](../FLORIAN.md)).

The support has two parts:

| Part | Where | What it does |
|---|---|---|
| `tensor.conv2d` | the PR | Computes rows of a quantized (8-bit) 2D convolution, full or depthwise. It knows nothing about networks. |
| `Network` | the library `packages/gestures` of close2/entrance-sensors (private so far), written in Toit | Reads a model, decides which rows of which layer to compute when, and interprets the result. |

The first user recognizes 12 hand signs in the pictures of an ESP32-CAM (160x120, grayscale), with a network of 18 layers and 12.4 million multiplications per picture.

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
| A call from Toit with 14 arguments | about 40 µs |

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

- **On the host:** 200 random convolutions against a simple implementation in Toit, as a whole and in pieces through ring buffers, and the checks of the arguments (`tests/tensor-test.toit` in the PR).
- **On the ESP32:** the same, which runs the MAC16 code, and the network of 18 layers computed once as whole tensors and once through ring buffers of three sizes. The results are identical byte for byte. This ran on `pending/all` with the PR on top, not on the PR branch.
- **In use:** the entrance sensor of close2/entrance-sensors runs it since 2026-12-25.

## What is missing

- **RISC-V and ESP32-S3:** they use the portable loop, and were not built or measured. The S3 has vector instructions that would fit.
- **The second core:** half of the output channels could run there. We expect up to 40%.
- **Faster flash:** in QIO mode at 80 MHz the weights would cost a quarter. That needs a new bootloader, so it can't be changed over the air.
- **A package:** `Network` is part of a private project. It should become a package of its own when the primitive is in a release.
- **The camera delivers 12 pictures per second in grayscale** at 160x120, and 50 as JPEG. The driver in `esp32-cam` divides the clock of the sensor by 4 for uncompressed formats on the original ESP32, like the driver of Espressif. We didn't try a smaller divider.

## Trying it

The PR branch is `tensor-conv2d` of `close2/toit`. It is in the list of `pending/all` (see [`assembling.md`](assembling.md)), but that branch wasn't assembled again since. Until then: `pending/all` at `76b651539` with the commit of the PR on top, and `CONFIG_TOIT_TENSOR=y` in the `sdkconfig.defaults` of the toolchain.
