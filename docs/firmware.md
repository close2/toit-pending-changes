# Building and flashing the custom firmware (ESP32 camera stack)

Needed until the PRs in `STATUS.md` are in an official Toit release. Branch: [`close2/toit` `camera-stack`](https://github.com/close2/toit/tree/camera-stack).

Other branches: `pending/all` (camera stack plus the `toit-sdk` PRs) and `pending/nebenuhr` (plus the BLE host) are described in [`assembling.md`](assembling.md); everything below works the same with them.

## What the branch is

`esp32-dvp` (already contains `esp-idf-6.1.1` and the crypto fixes) plus the TCP fix #3451. (#3452, the lwIP listener fix, was merged upstream on 2026-12-20; `pending/all` has it through master, `camera-stack` does not have current master.) The `third_party/esp-idf` submodule points at the fork `close2/esp-idf` (branch `patch-head-6.1.1`).

Status of verification (2026-12-19): the `esp32-dvp` branch was built and run on an AI-Thinker ESP32-CAM (OV2640, 4 MB PSRAM). #3451 and #3452 were verified separately on top of it (#3452 is upstream now). The merged `camera-stack` branch itself has been merge-checked but **not rebuilt**; treat the first build as a verification step.

## Build

```bash
git clone --recursive -b camera-stack git@github.com:close2/toit.git
cd toit
# ESP-IDF tools for 6.1.1 must be installed; then:
. third_party/esp-idf/export.sh
make sdk            # host SDK with the toit tool (needed to assemble images)
```

The classic-ESP32 camera boards need PSRAM. The upstream `toolchains/esp32` config has no PSRAM, so the variant used here is `toolchains/esp32` with three extra lines in `sdkconfig.defaults` (see `firmware/sdkconfig.defaults.spiram.add`):

```bash
cp -r toolchains/esp32 toolchains/esp32-spiram
cat /path/to/toit-pending-changes/firmware/sdkconfig.defaults.spiram.add >> toolchains/esp32-spiram/sdkconfig.defaults
make IDF_TARGET=esp32 ESP32_CHIP=esp32-spiram esp32
```

(That exact invocation follows from the Makefile; the build that was tested was configured by hand with the same `-C toolchains/esp32 ... sdkconfig.defaults` input and built with `ninja -C build/esp32-spiram`.) The result is `build/esp32-spiram/firmware.envelope`. `CONFIG_TOIT_ENABLE_DVP` is on by default for esp32 in the DVP PR; the line is kept in the add-file to be explicit.

## Partition table

The image is about 29 KB larger than the default 0x1a0000 app slot, so use `firmware/partitions-esp32-cam.csv` (app slots 0x1c0000, `programs` partition 0x60000). It is the default `toolchains/esp32/partitions.csv` with those two sizes changed.

## Install an application and flash (4 MB boards)

```bash
TOIT=build/host/sdk/bin/toit
$TOIT compile --snapshot -O2 -o app.snap main.toit
$TOIT tool firmware container install -e build/esp32-spiram/firmware.envelope -o app.envelope main app.snap
# Optional Wi-Fi: --config=cfg.json with {"wifi": {"wifi.ssid": "...", "wifi.password": "..."}}
$TOIT tool firmware extract -e app.envelope --format=image \
    --partitions=firmware/partitions-esp32-cam.csv -o app-image.bin
esptool --chip esp32 --port /dev/ttyUSB0 --baud 460800 write_flash 0 app-image.bin
```

Do not commit images made with `--config`; they contain the Wi-Fi password.

## Board notes (AI-Thinker ESP32-CAM)

* The USB-serial adapter resets the board when a serial program opens the port (DTR/RTS), so attaching a terminal reboots the application.
* GPIO0 must be tied to GND to enter the bootloader on boards without an auto-reset circuit.
