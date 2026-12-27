# Migrating a project

## Onto the custom stack (today)

1. Build and flash the firmware from `docs/firmware.md`. Projects that run with the `toit` host tool need a host SDK that matches (`make sdk` in the same checkout).
2. Camera projects: depend on `github.com/toit-pkg/toit-esp32-cam` (package name `esp32-cam`). It is not in the package registry yet, so `toit pkg install esp32-cam` does not find it. Declare it by URL and pin it in `package.lock`:

   ```yaml
   # package.yaml
   dependencies:
     esp32-cam:
       url: github.com/toit-pkg/toit-esp32-cam
       version: ^0.1.1
   ```
   ```yaml
   # package.lock
   prefixes:
     esp32-cam: toit-cam
   packages:
     toit-cam:
       url: github.com/toit-pkg/toit-esp32-cam
       name: esp32-cam
       version: 0.1.1
       hash: 2fa9c846cf91bcaa8d2fd32bf1635666208cd215
   ```
   `toit pkg install` (no arguments) then fetches it.
3. TCP servers: guard `ServerSocket.accept` against a spurious `null` (see the `accept-null` item in `STATUS.md`).
4. Keep the `environment: sdk:` constraint at the version of your custom build (e.g. `^2.0.1-pre.80`), not at a release that does not have `esp32.dvp`.

5. Projects that need the other open SDK changes (no-native-TLS envelope, compact firmware, ...) or the BLE host build from `pending/all` or `pending/nebenuhr` instead (`docs/assembling.md`). nebenuhr uses SDK releases made from `pending/nebenuhr` (`v2.0.1-ble-host.N`, in nebenuhr's GitLab package registry) and the no-native-TLS envelope; its image does not fit the OTA slot with the standard envelope.

## Back to official releases (as items get merged)

`tools/status.py` lists, for every merged PR, the first release that contains it and the steps from `status.json` (`on_merged`). The general order:

1. SDK release with the PR available: raise `environment: sdk:`; stop using the custom firmware (`docs/firmware.md`) once all of the group's *required* items are released.
2. Remove workarounds that item lists.
3. Packages that moved into the registry: replace the `url` + `hash` pin by `toit pkg install <name>`.
4. Move the item to a "done" note in `status.json` (or delete it) and regenerate `STATUS.md`.
