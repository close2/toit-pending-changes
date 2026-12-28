# Cameras on the ESP32 (`dvp`)

Everything we know about [toitlang/toit#3437](https://github.com/toitlang/toit/pull/3437), as of 2026-12-23. It implements the feature request [#218](https://github.com/toitlang/toit/issues/218) (support for the ESP32-CAM). In contrast to the PRs for `ulp.spawn` and `deferred`, it is meant to be merged.

The support has two parts:

| Part | Where | What it does |
|---|---|---|
| `dvp` | the PR | Receives frames from any camera with a parallel 8-bit interface (DVP). It knows nothing about specific sensors. |
| `esp32-cam` | the package [toit-pkg/toit-esp32-cam](https://github.com/toit-pkg/toit-esp32-cam), written in Toit | Configures the sensor over I2C, generates its clock with `gpio.pwm`, and has the pins of eight common boards. So far for the OV2640. |

With the package, a picture needs a few lines:

```toit
import esp32-cam show *

main:
  camera := Camera
      --pins=PinConfig.AI-THINKER
      --frame-size=FRAMESIZE-VGA
      --format=PIXEL-FORMAT-JPEG
      --jpeg-quality=12
      --buffer-count=1
  try:
    jpeg := camera.take-picture
    print "Captured $jpeg.size bytes"
  finally:
    camera.close
```

The package uses this API of the PR:

```toit
port := dvp.Port
    --data=[5, 18, 19, 21, 36, 39, 34, 35]
    --pclk=22
    --vsync=25
    --href=23
    --buffer-size=65536
    --jpeg
port.start
port.read-frame: | bytes/ByteArray timestamp-us/int |
  // The bytes are only valid in this block.
  print "Captured $bytes.size bytes"
port.close
```

## Design decisions

| Decision | Why |
|---|---|
| Only the capture is native. Sensors, clock and pins are in a package | A new sensor or board doesn't need a new firmware. |
| `read-frame` lends the frame to a block, without a copy | A frame can be larger than the free internal RAM. After the block, the byte array has size 0, so that a program can't read a buffer that is already being overwritten. |
| Incomplete frames are dropped and counted (`dropped-frames`) | A program never gets half a picture. JPEGs are checked for their start and end markers, other formats for their exact size. |
| The internal DMA memory is only allocated between `start` and `stop` | On the original ESP32 this is 32 KB. A device that only takes a picture from time to time has it for other things. |
| 1 to 3 frame buffers, in PSRAM if there is some | With one buffer, frames are lost while the program reads one. With two, streaming works without losses. |

The PR also changes `gpio.pwm`, so that it can generate the clock of 20 MHz that the sensors need.

## Size of the change

GitHub shows many more files, because the PR contains the commits of [#3436](https://github.com/toitlang/toit/pull/3436) (ESP-IDF 6.1.1). **The camera support itself is 17 files with about 3,900 new lines:** 2,259 in `dvp_esp32.cc`, 518 in `lib/dvp.toit`, and 902 in tests. See [only these changes](https://github.com/close2/toit/compare/esp-idf-6.1.1...esp32-dvp).

## Numbers

Measured on an AI-Thinker ESP32-CAM (original ESP32, 4 MB PSRAM, OV2640), unless noted.

### Speed

JPEG with quality 12 and two buffers, ten frames per size, without sending them anywhere. No frame was dropped.

| Resolution | Frames per second | Average size |
|---|---|---|
| 160x120 | 50.1 | 1.3 KB |
| 320x240 | 50.1 | 2.8 KB |
| 640x480 | 25.0 | 7.6 KB |
| 800x600 | 25.0 | 11.5 KB |
| 1024x768 | 12.5 | 18.6 KB |
| 1600x1200 | 12.5 | 46.1 KB |

- The sensor is the limit here, not Toit: these are the rates at which it delivers frames with our settings.
- The camera looked at a plain surface. Pictures with more detail are larger.
- **Longer run:** 100 frames of 640x480 at 25.1 frames per second, no frame dropped, and no memory lost.
- **Over Wi-Fi:** the web demo delivered 182 JPEGs in 8 seconds, about 23 frames per second. This was a single run at 640x480.
- **Analyzing pixels in Toit is slow:** the motion detector reads all 19,200 pixels of a frame twice, and manages about 2 frames per second.

### Cost

| What | Cost |
|---|---|
| Code of `dvp_esp32.cc` in the firmware for the ESP32 | about 9 KB of flash, of which about 0.6 KB is in IRAM. From the map file, without the smaller changes in other files |
| Internal RAM on the original ESP32, between `start` and `stop` | 32 KB for DMA and 3 KB for the stack of a task. From the source code |
| Frame buffers | chosen by the program, in PSRAM if there is some |

The firmware with PSRAM and ESP-IDF 6.1.1, together with the web demo, is 29 KB too large for the default app partition (0x1a0000). We use 0x1c0000. Most of that is not due to the camera support.

## What was tested

- **On an ESP32-CAM with an OV2640:** JPEG, RGB565, YUV422 and grayscale, the controls of the sensor, changing the format while running, closing and opening again. All of it passed.
- **On two other ESP32 boards, without a camera:** a loopback test, where the chip generates the signals of a camera itself.
- **On the host:** tests of the arguments, and the tests of the package.
- **Demos on the ESP32-CAM:** [tests and measurements over the serial port](https://github.com/close2/esp32-cam-cli-showcase), [a web page with live video](https://github.com/close2/esp32-cam-web-studio), and [a motion detector that encrypts its pictures](https://github.com/close2/esp32-cam-edge-motion).

The measurements above are from 2026-12-19. On 2026-12-28, the current version with ESP-IDF 6.1.1 and the new API ran on an ESP32-CAM with 2 MB of usable PSRAM:

- **Live video over Wi-Fi for 31 minutes:** 29,358 pictures at 640x480, none damaged, no memory lost. The network limited it to 15.8 pictures per second.
- **126 changes** of size, format and buffers, 200 times open and close, 20 deep sleeps, and 100 containers killed while capturing: no errors, no memory lost.
- **Limit:** while the flash is written, the PSRAM can't be used, so frames are dropped. With a write every 30 ms, uncompressed pictures of 320x240 and larger don't arrive until the writes end.

## What is missing

- **ESP32-S3:** the code is there and builds, but it never ran with a camera. We don't have a board.
- **ESP32-P4:** there is code, but it is switched off in the default configuration. If it is switched on, the native firmware compiles and links (checked for chips before revision 3). It never ran.
- **Other sensors:** only the OV2640 has a driver.
- **PSRAM:** the default firmware doesn't use it. `esp32-spiram` in `toitlang/envelopes` does. Without PSRAM, only small pictures fit; we haven't tested that.
- **#218 also asks for** saving pictures to an SD card. We haven't tried that together with the camera.
- **Publishing the package:** only makes sense when a release has `dvp`. Task `registry-publication` in [`STATUS.md`](../STATUS.md).

## Merge order

[#3436](https://github.com/toitlang/toit/pull/3436), then [#3437](https://github.com/toitlang/toit/pull/3437). The conflicts with other PRs are in [`merge-order.md`](merge-order.md).

## Trying it

[`firmware.md`](firmware.md) describes how to build and flash the firmware, and [`migration.md`](migration.md) how to use the package.
