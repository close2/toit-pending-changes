# Assembling the branches with all open changes

This is for an agent (or a person) who needs a Toit checkout, firmware or
package set that contains every open close2 change, or who has to update
those branches after upstream moved on or a PR changed.

## The branches

```
toitlang/toit master ───────────────────────────────┐
close2 camera PR branches ──► camera-stack ─────────┤
close2 open PR branches (#3451, #3436-#3438) ─────┴─► pending/all ──┐
                                                                      ├─► pending/nebenuhr ─► SDK v2.0.1-ble-host.N
toitlang floitsch/ble-host (#3280) + master ─► pending/ble-host-on-master ┘     (nebenuhr's GitLab registry)

toitware/mqtt main + #118 + #119 ─► close2/mqtt pending/all
```

All `pending/*` and `camera-stack` branches live in `close2/toit` (or
`close2/mqtt`). `status.json` (`stacks`) lists the sources of each branch in
merge order; `tools/status.py` shows whether a branch is stale.

Package repositories where a single branch already holds every open change
need no assembly (`single_branch` in `status.json`):

| repository | branch | contains |
|---|---|---|
| close2/toit-tls13 | `client-certificates` | close2/toit-tls13#1 and #2 (stacked); #3 to #8 are only together in the local branch `all-fixes` |
| close2/toit-zygote | `main` (tag v2.0.2) | kasperl/toit-zygote#5, #6 (closed), 0d07f97 and close2/toit-zygote#1 (smaller PRs replace #6, see the task `zygote-upstream`) |
| close2/mqtt | `pending/all` | toitware/mqtt#118 and #119 |

## Quick start: a checkout with everything

```bash
# Toit with all open close2 changes (add the BLE host: -b pending/nebenuhr)
git clone --recursive -b pending/all https://github.com/close2/toit.git
cd toit
third_party/esp-idf/install.sh esp32          # ESP-IDF 6.1.1 tools (esp32,esp32s3,esp32c3,... as needed)
make sdk                                       # host SDK in build/host/sdk
bash -c '. third_party/esp-idf/export.sh && make esp32'   # build/esp32/firmware.envelope
```

The `third_party/esp-idf` submodule is `close2/esp-idf` (branch
`patch-head-6.1.1`); `--recursive` takes a few minutes. A second worktree of
the same repository needs its own `git submodule update --init --recursive`:
the Makefile hardcodes `third_party/esp-idf` in several checks.

Envelope without native TLS (for applications that only use toit-tls13):

```bash
cp -r toolchains/esp32 toolchains/esp32-notls
sed -i 's/^CONFIG_TOIT_TLS=y/# CONFIG_TOIT_TLS is not set/' toolchains/esp32-notls/sdkconfig
bash -c '. third_party/esp-idf/export.sh && make esp32 ESP32_CHIP=esp32-notls IDF_TARGET=esp32'
```

Packages from the branches above: clone them and use them as local packages
(`toit pkg install --local <path>`; with an absolute path this needs the
SDK fix #3434, which `pending/all` has).

## Updating a branch

1. `python3 tools/status.py` (or `tools/assemble.py <id> --check`) shows which
   sources have new commits.
2. `tools/assemble.py <id>` clones the repository into `../work/<repo>`
   (override with `--dir`), checks out the branch and merges the new commits
   of every source in order. It stops on a conflict; resolve it following the
   section of that stack below, `git commit`, and run the script again.
   `git rerere` is on, so a resolution is reused when the same conflict comes
   back.
3. Build and test (see the stack's section).
4. `tools/assemble.py <id> --push`.

Order when several are stale: `camera`, then `all`, then
`ble-host-on-master`, then `nebenuhr` (which merges the previous two).
`mqtt` is independent.

`--from-scratch` rebuilds a branch from its base instead of updating it. That
replays every conflict below; only use it when a source was rewritten
(force-pushed) in a way that makes merging the new version messy.

When a PR is merged upstream: leave its source in the list until the merge is
in `toitlang:master` (then merging it is a no-op), and remove it afterwards
(edit `status.json`).

If the merge squashed the PR (as toitlang/toit does), the PR branch is no
longer an ancestor of master. Merging master into a stack that has the PR
branch conflicts in the files the PR touched when the stack carries a changed
version of them (a port, or review fixes the PR branch did not have yet).
Resolve those files towards the stack's version (ports) or towards master
(review fixes), see the sections below; then drop the PR branch from
`merge`.

## Environment notes (from building on Debian 13)

* The version (`toit version`) is computed when CMake configures. After
  tagging, run `make rebuild-cmake` before `make sdk`, or the old version
  stays in `build/host/sdk/VERSION` and in the envelopes built afterwards.
* Host tests: `make build-test-assets`, `make download-packages`, then
  `cd build/host/tests && ctest -j16 -C slow --label-exclude flaky`.
  In a container without valgrind, a serial device and with restricted
  networking, `uart-test`, `udp-reuse-port-test` and
  `valgrind/hello-world-test` fail on master too. `tls-test-slow` is
  labelled flaky (internet sites).
* The ESP32 build uses `build/host/sdk` for the system snapshot, so build the
  host SDK of the same checkout first.

## Section `camera`

Clean merges. Build/test: `docs/firmware.md`.

## Section `all`

Sources merge cleanly except **`native-tls-option` (#3432)**, which conflicts
with the IDF 6.1.1 branch in `src/primitive_crypto.cc` and
`src/resources/tls.cc`. #3432 moves the error mapping the crypto primitives
need out of the TLS code (into `src/mbedtls_common.{h,cc}`) so TLS can be
compiled out; the IDF 6.1.1 branch rewrote the crypto primitives on PSA. The
resolution (commit `bae870b7d` on `pending/all`):

* `primitive_crypto.cc`: keep the IDF 6.1.1 (PSA) side of every hunk, then
  replace `tls_error(null, process, X)` by `mbedtls_error(process, X)` and
  `is_tls_malloc_failure` by `is_mbedtls_malloc_failure`.
* `tls.cc`: take the #3432 side (no `is_tls_malloc_failure`, message from
  `mbedtls_error_message`).
* `mbedtls_common.cc` for Mbed TLS 4: includes `psa/crypto.h`,
  `mbedtls/private/bignum.h`, `mbedtls/ssl.h`, `mbedtls/x509.h`;
  `is_mbedtls_malloc_failure` = the IDF 6.1.1 branch's `is_tls_malloc_failure`
  (all `*_ALLOC_FAILED` are `PSA_ERROR_INSUFFICIENT_MEMORY` now); the
  embedded message adds the `PSA error %d` case.
* Move `ensure_psa_crypto_initialized()` and the tagging allocator
  (`tagging_mbedtls_calloc/free`) from `tls.cc` to `mbedtls_common`; they are
  needed with TLS off. Declare it as `int32_t` (= `psa_status_t`; `int` would
  not match on Xtensa). `vm.cc` includes `mbedtls_common.h` instead of
  `resources/tls.h`.

**`esp32-system-heap-reserve` (#3462)** conflicts in the `toolchains/*/sdkconfig`
files, which the IDF 6.1.1 branch regenerated. Keep the pending/all side and
add the new option in front of `CONFIG_TOIT_SYSTEM_SOURCE`. In the IDF 6
format every default value is preceded by a `# default:` line, so the result
must read:

```
# default:
CONFIG_TOIT_SYSTEM_HEAP_RESERVE=8192
# default:
CONFIG_TOIT_SYSTEM_SOURCE="system/extensions/esp32/boot.toit"
```

`make esp32` must leave `toolchains/esp32/sdkconfig` unchanged afterwards.

Build/test: host SDK + full host test suite; `make esp32` and the
no-native-TLS variant must build.

Verification 2026-12-21: `pending/nebenuhr` (a superset of `pending/all`) built
as host SDK + both ESP32 envelopes (`esp32`, `esp32-notls`), host suite 1604 of
1607 (the 3 known environment failures: `uart-test`, `udp-reuse-port-test`,
`valgrind/hello-world-test`); `toolchains/esp32/sdkconfig` unchanged by the
build. `pending/all` and `camera-stack` were not built on their own.

### 2026-12-26: primitives for home-mic

toitlang/toit#3831 (`audio-keyword-features`) and toitlang/toit#3741 (`tensor-conv2d`) both add lines at the end of `MODULE_AUDIO` in `src/primitive.h`. Keep both: the three audio primitives, and then `MODULE_TENSOR`.

### 2026-12-21: master with #3430-#3434, #3452, #3461-#3463 merged in

Merging `toitlang:master` (which squashed those PRs) into `pending/all`
conflicts in 12 files (commit `76b651539`):

* `src/mbedtls_common.{cc,h}`, `src/primitive_crypto.cc`,
  `src/resources/tls.cc`: master has the unported #3432. Take this branch's
  side (the PSA port above). One change of master has to be re-applied by
  hand: #3459 (`Scheduler::gc_on_scheduler_thread()` instead of `gc(...)` in
  the mbedTLS allocation hook), which now lives in `tagging_mbedtls_calloc`
  in `mbedtls_common.cc`.
* `toolchains/*/sdkconfig`: take this branch's side (IDF 6.1.1 format; it
  already has `CONFIG_TOIT_SYSTEM_HEAP_RESERVE=8192`).
* `tools/firmware.toit`: take master's side. #3433 changed in review (DROM
  extension header update, layout edge cases, `tests/firmware-drom-layout-test`);
  the PR branch before that was what `pending/all` had.
* `src/resources/wifi_esp32.cc`: keep this branch's `esp_wifi.h` include inside
  the `#if` (not on ESP32-P4) and add master's `esp_heap_caps.h`.

## Section `ble-host-on-master`

2026-12-21 (commit `8bf9bc0d0`, 28 new master commits): conflicts in
`src/primitive_crypto.cc`, `src/resources/tls.cc`,
`toolchains/idf/components/toit/Kconfig` and `src/resources/ble_esp32.cc`.
Keep `ble_esp32.cc` deleted (master only changed NimBLE code in #3459); keep
both Kconfig options (`TOIT_SYSTEM_BLE`, then `TOIT_SYSTEM_HEAP_RESERVE`);
keep the `mbedtls/constant_time.h` include next to master's `pk.h`/`rsa.h`;
take master's `tls.cc`, because master moved the error text into
`mbedtls_error_message` (`mbedtls_common.cc`), and add the BLE host's
`ECP - Invalid private or public key` case there (`err == MBEDTLS_ERR_ECP_INVALID_KEY`).

First merge of master into `floitsch/ble-host` conflicted in 9 files (commit
`106736289`):

* keep both `M(zephyr, ...)` and `M(ble_hci, ...)` plus the
  `MODULE_BLE_HCI` block in `src/primitive.h`;
* keep the BLE host's `constant_time_equals` primitive
  (`type_primitive_crypto.cc`; BLE pairing uses `crypto.compare`);
* keep `src/resources/ble_esp32.cc` deleted (NimBLE backend; master's #3319
  only fixed NimBLE);
* take master's side in `.gitignore`, `actions/test-host/action.yml`,
  `lib/gpio/adc.toit`, `lib/system/watchdog.toit`,
  `src/primitive_watchdog.cc`, `tests/system-watchdog-test.toit`.

Not built on its own (it is an input of `nebenuhr`).

## Section `nebenuhr`

Merging `pending/ble-host-on-master` into `pending/all` (commit `04004e528`):

* `toolchains/esp32*/sdkconfig`: take the IDF 6.1.1 file, delete all
  `CONFIG_BT_NIMBLE_*`/`CONFIG_NIMBLE_*` lines, set
  `# CONFIG_BT_NIMBLE_ENABLED is not set` and `CONFIG_BT_CONTROLLER_ONLY=y`
  (the BLE host's only real choice), then let IDF 6.1.1 regenerate them:
  `make esp32` for esp32, and for the others
  `IDF_TARGET=<chip> python third_party/esp-idf/tools/idf.py -C toolchains/<chip> -B build/<chip> reconfigure`.
  This also adds `CONFIG_TOIT_SYSTEM_BLE=y`.
* `src/event_sources/ev_queue_esp32.cc`: reserve both `DVP_EVENT_QUEUE_SIZE`
  and `BLE_HCI_QUEUE_SIZE`.
* `src/primitive_crypto.cc`: PSA includes plus `mbedtls/constant_time.h`
  (for `constant_time_equals`); `ec_compute_shared_secret` exactly as on
  `pending/all` (the automatic merge drops its result allocation).
* Mbed TLS 4 rejects invalid EC public points while parsing
  (`MBEDTLS_ERR_PK_INVALID_PUBKEY`) or in the key agreement
  (`PSA_ERROR_INVALID_ARGUMENT`). The BLE pairing
  (`lib/ble/implementation_/sc-ecdh.toit`) recognizes an invalid peer key only
  by the message "ECP - Invalid private or public key". So
  `ec_invalid_point_error` maps both to `MBEDTLS_ERR_ECP_INVALID_KEY` in
  `ec_get_der_helper` (public keys) and `ec_compute_shared_secret`, and
  `mbedtls_error_message` returns that message for it.
  `tests/ble-sc-ecdh-test`, `ble-smp-invalid-key-schedule-test`,
  `ble-smp-pairing-test` and `ble-security-transport-test` fail without this.
* `src/resources/tls.cc`: PSA side.
* After #3462 came in (2026-12-19): `toolchains/idf/components/toit/Kconfig`
  gets both new options, `TOIT_SYSTEM_BLE` first, then
  `TOIT_SYSTEM_HEAP_RESERVE`. In the sdkconfigs, keep the pending/nebenuhr
  side and add the reserve line (with its `# default:` marker) after
  `CONFIG_TOIT_SYSTEM_BLE=y`, as in section `all`. An untracked
  `toolchains/esp32-notls` copy picks the option up from the Kconfig default.

2026-12-21: merging the new `pending/all` (`539d95ed8`) only conflicts in
`ble_esp32.cc` (keep deleted: #3459 changed NimBLE code only). Merging the new
`pending/ble-host-on-master` (`d3f426a9d`) conflicts in `mbedtls_common.cc`,
`primitive_crypto.cc` and `tls.cc`: take this branch's side everywhere (it
already has the PSA port, `constant_time_equals`, the EC error mapping and the
`gc_on_scheduler_thread` hook). The `ble-host-on-master` branch has its own
unported versions of these files, so check that the result still has
`MBEDTLS_ERR_ECP_INVALID_KEY` in `mbedtls_common.cc` and
`gc_on_scheduler_thread` in `tagging_mbedtls_calloc`.

Build/test: full host suite (`ctest -R "ble-|crypto|tls"` first), `make esp32`
and the no-native-TLS envelope, then the nebenuhr release and hardware test
below.

### 2026-12-22: all PRs of the stability audit (branch `fixes/nebenuhr`)

`fixes/nebenuhr` = `pending/nebenuhr` + all open PRs of the audit + the BLE
PRs. It exists only locally (in `~/projects/toit`), and so does its ESP-IDF
commit (branch `fixes-6.1.1` in `third_party/esp-idf`: `patch-head-6.1.1` +
close2/esp-idf#1 + the RMT fix of toitware/esp-idf#140). Push that commit to
close2/esp-idf before pushing the Toit branch. Conflicts and their resolution:

* `fix-flash-erase-steps` and #3469 in `system/flash/registry.toit`: call
  `erase_`, then create the reservation, then adjust the hole.
* `fix-esp32-error-paths`: keep the stack's side for the power-management lock,
  both includes in the RTC-memory code.
* `fix-lwip-error-names` and #3471 in `tcp.toit`: the try/finally that closes
  the socket, with the new error mapping inside.
* #3484 (failed allocations of MbedTLS): ported to PSA.
  `MbedTlsAllocationCheck` is in `mbedtls_common`; its constructor calls
  `ensure_psa_crypto_initialized`, and `tagging_mbedtls_calloc` counts. The
  crypto primitives return `allocations.error(...)`; the shared secret uses
  `allocations.error(process, ec_invalid_point_error(...))`.
* #3486 (retry AES operations that run out of memory): ported to PSA
  (2026-12-23). PSA aborts a failed AEAD operation, so its state can't be
  restored as in the PR. `aes_memory_available` checks for the memory of the
  AES-DMA driver before the operation instead. Only compiled for the ESP32-C3, not
  tested on hardware. The nebenuhr build of 2026-12-23 (69a53d2c8) doesn't have it;
  the ESP32 of nebenuhr has no AES-DMA and isn't affected.
* The RMT PR wins over the stack, but `in()` stays `FORCE_INLINE`. The ESP-IDF
  cherry-pick keeps the memset of 6.1.1 and adds the `hw_done` loop.
* WiFi: `~WifiResourceGroup` uses `wifi_driver_deinit`; NVS errors other than
  "no memory" are ignored.
* `ble-timeouts` and `ble-slow-reader`: both imports in `link.toit`. The limits
  for waiting BLE calls are 22 and 20 because of the 32 RPC workers.
* #3530 and #3469: `Interpreter::gc` only retries when the allocation failure
  isn't recoverable; `leave_primitive` resets both flags.
* Gold files: `ninja update_gold update_minus_s_gold update_type_gold`.

2026-12-23: all PRs were updated to master 131b4b460 (#3465, #3529), and
`fixes/nebenuhr` contains every open PR again, as do these local branches:
`fixes/all` = `pending/all` (without the BLE host), `ble-all-fixes` (BLE PRs on
`floitsch/ble-host`), `pending/ble-host-on-master` (the same with master),
`pending/nebenuhr` = `fixes/nebenuhr`, and `camera-stack` (#3436-#3438, #3451).

* #3438, #3436 and #3437 have the resolution of `pending/all` themselves now. When
  they are merged into a stack, keep the stack's side of `primitive_crypto.cc`,
  `mbedtls_common.*`, `wifi_esp32.cc` and the sdkconfigs.
* On #3438, `~WifiResourceGroup` really deinitializes the driver, so it resets
  `wifi_driver_initialized`. With #3526, `wifi_driver_deinit` does that.

* #3485 and #3436 merge cleanly but don't build together (except for the ESP32):
  `toit_esp32.cc` needs `esp_aes_init` and `mbedtls/private/bignum.h` with
  MbedTLS 4. Build an ESP32-C3 or S3 envelope too, not only the ESP32 one.

The order in which the PRs should be merged is in [merge-order.md](merge-order.md)
and in the descriptions of the PRs.

toit-tls13: branch `all-fixes` = `client-certificates` + #3 to #8. nebenuhr:
branch `toit-all-fixes`, whose `package.lock` uses `path: ../tls13`. Running
`toit pkg install` can put the released package back; check with
`grep "path: ../tls13" package.lock` before building. The path needs a checkout
of toit-tls13's `all-fixes` next to nebenuhr's, in a directory `tls13`.
The branch also restarts the HTTP listener when it runs out of memory.

The final build is 69a53d2c8; later commits only add gold files. Run `ctest -C health`
too, plain `ctest` leaves these tests out. 18,384 bytes headroom in the OTA
slot. On an ESP32
without PSRAM, HTTPS configured, one HTTP request per second and a BLE central
in a loop: 1 and 3 restarts in 25 minutes (.5: 6); 90 s HTTPS every 4 minutes:
1 restart in 11 rounds (.5: 11 in 10). The rest is lack of memory. The build and
hardware test scripts are in `~/projects/toit-audit-2026-12-22/scripts`.

### Releasing the nebenuhr SDK

1. `git tag -a v2.0.1-ble-host.N` on `pending/nebenuhr`, `make rebuild-cmake`,
   `make sdk`, then build both envelopes (`esp32`, `esp32-notls`) so they
   carry the new version.
2. Host SDK tarball that runs on older distributions (CI uses
   debian:bookworm): build against an Ubuntu 22.04 sysroot
   (`J=~/cache/jammy-sysroot/root`):
   `env BUILD=build-jammy CC=clang CXX=clang++ CFLAGS=--sysroot=$J CXXFLAGS=--sysroot=$J LDFLAGS="--sysroot=$J -fuse-ld=lld -Wl,--as-needed" make sdk`,
   `DESTDIR=<out> BUILD=build-jammy make install prefix=/toit`; check
   `objdump -T` shows nothing above `GLIBC_2.34`; `tar -C <out> -czf toit-linux-x64.tar.gz toit`.
3. Gzip the envelopes as `firmware-esp32.envelope.gz` and
   `firmware-esp32-no-native-tls.envelope.gz`; upload all three to
   the generic package `toit-sdk/v2.0.1-ble-host.N` of nebenuhr's GitLab project (the URL is in nebenuhr's `.gitlab-ci.yml`)
   (`curl --upload-file` with `Authorization: Bearer $(glab config get token --host gitlab.com)`);
   push the tag to close2/toit.
4. nebenuhr: bump `TOIT_VERSION` in `.gitlab-ci.yml` and the README, build
   (`make all` downloads the envelope for `toit version`), check the OTA
   headroom it prints, run `toit run tests/tests.toit`.
5. Hardware (on the HIL rig, inside its lock): full-flash the last released
   nebenuhr, OTA the new `firmware.bin` over REST, wait for
   `firmware_validation_pending: false`, provision HTTPS
   (`scripts/provision-cert.sh`, token via stdin) and check HTTPS, BLE GATT
   test, OTA back and forth; deprovision (`DELETE /api/v1/tls`) at the end.
   Use a BLE central with its own adapter, never the HIL host's Bluetooth (it
   shares a combo card with the test AP and knocks the boards off Wi-Fi). Other
   nebenuhr clocks may be in BLE range: select the board by its MAC
   (Wi-Fi MAC + 2), not just the name prefix.

v2.0.1-ble-host.5 (2026-12-20): adds #3461 and #3462. Image 1,922,768 bytes
(43,312 bytes below the OTA slot) on the no-native-TLS envelope. 15 min HTTP
poll: no reboot, one 4 s timeout in 897 requests, lowest system free memory
8,536 bytes (.4: three reboots in 20 minutes). The jammy build directory
(`build-jammy`) needs its own `make rebuild-cmake` after tagging, otherwise
the tarball reports the previous version.

v2.0.1-ble-host.4 (2026-12-19): image 1,922,720 bytes (43,360 bytes below the
OTA slot) on the no-native-TLS envelope; 1,977,344 bytes (does not fit) on the
standard one. System heap ~1-2 KB lower than with .3.

## Section `mqtt`

Clean merges. Test: `cd tests && toit pkg install && toit run client_test.toit`
(and `close-unstarted-test.toit`, `full_client_test.toit`,
`reconnect_close_test.toit`, `simple_client_test.toit`).
