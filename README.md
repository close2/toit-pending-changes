# toit-pending-changes

Tracks changes to Toit (and Toit packages) that are written but not yet merged or released upstream, and tells projects that depend on them what to do now and what to migrate once they land.

* [`FLORIAN.md`](FLORIAN.md): what we would like the maintainer of Toit to look at, and our questions. Answers go to [issue 1](https://github.com/close2/toit-pending-changes/issues/1).
* [`STATUS.md`](STATUS.md): live state of every tracked PR, which release contains it, and what to do about it. Regenerate it with `tools/status.py --write` (needs `gh`).
* [`status.json`](status.json): the source of truth (PRs, branches, workarounds, migration steps per PR).
* [`docs/assembling.md`](docs/assembling.md): the branches that combine all open changes (`pending/all`, `pending/nebenuhr`, ...), how to check them out, update them (`tools/assemble.py`) and resolve the known merge conflicts.
* [`docs/merge-order.md`](docs/merge-order.md): which open PRs depend on or conflict with each other.
* [`docs/ulp.md`](docs/ulp.md): Toit code on the ULP of the ESP32 (toitlang/toit#3618): numbers, tests, limits and alternatives.
* [`docs/deferred.md`](docs/deferred.md): the `deferred` statement (toitlang/toit#3641): design, numbers, tests and alternatives.
* [`docs/statemachine-package.md`](docs/statemachine-package.md): the package for state machines, and the improvements of the compiler that came out of it.
* [`docs/try-catch.md`](docs/try-catch.md): a proposal for `catch` clauses, with a prototype.
* [`docs/statemachine.md`](docs/statemachine.md): the syntax for state machines (toitlang/toit#3696), which was rejected: design, rules, numbers and tests.
* [`docs/camera.md`](docs/camera.md): cameras on the ESP32 (toitlang/toit#3437): numbers, tests, design and what is missing.
* [`docs/tensor.md`](docs/tensor.md): small neural networks on the ESP32 (toitlang/toit#3741): design, numbers, tests and what is missing.
* [`docs/firmware.md`](docs/firmware.md): build and flash the custom firmware.
* [`docs/migration.md`](docs/migration.md): how to bring a project onto the custom stack, and back to official releases.
* [`AGENTS.md`](AGENTS.md): instructions for coding agents working in other repositories.

## Groups tracked

| Group | What |
|---|---|
| `toit-sdk` | SDK fixes and size options, all merged upstream on 2026-12-20 and waiting for a release: OTA state mask (#3430), malloc-failure verify (#3431), build without native TLS (#3432), compact firmware tool (#3433), absolute `package.lock` paths (#3434), WiFi disconnects (#3461), heap reserve (#3462), lost RPC reply (#3463) |
| `esp32-camera` | ESP-IDF 6.1.1, `esp32.dvp`, TCP `accept` fix (lwIP fix #3452 is merged) and the `esp32-cam` package with its demos |
| `ble-host` | the Toit BLE host (toitlang/toit#3280, not ours) on top of everything else |
| `packages` | pkg-http TLS wrapper, mqtt TLS wrapper and close fix, toit-tls13 TLS 1.2 / client certificates, toit-zygote |
| `gestures` | the `tensor.conv2d` primitive (toitlang/toit#3741) for the hand signs of the entrance sensor |
| `home-mic` | faster convolutions (#3817, #3818), aligned and internal byte arrays (#3820), audio primitives and a better Fourier transform (#3831, #3828), for a wake word on the ESP32; and times for I2S data and Wi-Fi (#3830, #3829), for combining the microphones of several boards; and microphones with a PDM output (#3836) |
| `nebenuhr` | what the nebenuhr clock needs: SDK `v2.0.1-ble-host.N` built from `pending/nebenuhr` |

## A checkout with every open change

```bash
python3 tools/assemble.py --list           # the assembled branches and their sources
git clone --recursive -b pending/all https://github.com/close2/toit.git              # all Toit PRs
git clone --recursive -b pending/nebenuhr https://github.com/close2/toit.git         # + BLE host
```

Packages: see the table in `docs/assembling.md`. To update a stale branch:
`python3 tools/assemble.py <stack>` (details and conflict resolutions in `docs/assembling.md`).

Add a project by adding a group and its items to `status.json` (fields: `id`, `repo`, `pr`, `branch`, `summary`, `required_for`, optional `workaround_until_merged`, and `on_merged` steps).
