# Instructions for agents in other repositories

You were pointed here because a project depends on Toit changes that are not (all) upstream yet.

1. Run `python3 tools/status.py` from a clone of this repository, or read `STATUS.md` (it may be stale; the script queries GitHub).
2. For each tracked item that is **MERGED and released**, follow its `on_merged` steps in the project you are working on (remove workarounds, raise the SDK constraint, switch to official packages).
3. For items still **OPEN**, keep the documented workaround and use the firmware described in `docs/firmware.md`.
4. Only remove a workaround if the project will no longer run on SDKs without the fix. The release column in `STATUS.md` says which SDK version has it.
5. Do not guess: if an item is merged upstream in a different shape than the PR (review often changes API), read the merged PR and update `status.json` first.
6. When you change the state of a tracked item (new PR, merged, closed, API changed), update `status.json`, run `tools/status.py --write` and commit.

Details: [docs/migration.md](docs/migration.md).
