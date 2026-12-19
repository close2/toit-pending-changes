# toit-pending-changes

Tracks changes to Toit (and Toit packages) that are written but not yet merged or released upstream, and tells projects that depend on them what to do now and what to migrate once they land.

* [`STATUS.md`](STATUS.md): live state of every tracked PR, which release contains it, and what to do about it. Regenerate it with `tools/status.py --write` (needs `gh`).
* [`status.json`](status.json): the source of truth (PRs, branches, workarounds, migration steps per PR).
* [`docs/firmware.md`](docs/firmware.md): build and flash the custom firmware.
* [`docs/migration.md`](docs/migration.md): how to bring a project onto the custom stack, and back to official releases.
* [`AGENTS.md`](AGENTS.md): instructions for coding agents working in other repositories.

## Groups tracked

| Group | What |
|---|---|
| `esp32-camera` | ESP-IDF 6.1.1, `esp32.dvp`, TCP `accept` / lwIP fixes and the `esp32-cam` package with its demos |
| `toit-misc` | other open toitlang/toit PRs by the same author, not part of a stack |

Add a project by adding a group and its items to `status.json` (fields: `id`, `repo`, `pr`, `branch`, `summary`, `required_for`, optional `workaround_until_merged`, and `on_merged` steps).
