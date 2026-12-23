# Instructions for agents in other repositories

You were pointed here because a project depends on Toit changes that are not (all) upstream yet.

1. Run `python3 tools/status.py` from a clone of this repository, or read `STATUS.md` (it may be stale; the script queries GitHub).
2. For each tracked item that is **MERGED and released**, follow its `on_merged` steps in the project you are working on (remove workarounds, raise the SDK constraint, switch to official packages).
3. For items still **OPEN**, keep the documented workaround and use the firmware described in `docs/firmware.md`.
4. Only remove a workaround if the project will no longer run on SDKs without the fix. The release column in `STATUS.md` says which SDK version has it.
5. Do not guess: if an item is merged upstream in a different shape than the PR (review often changes API), read the merged PR and update `status.json` first.
6. When you change the state of a tracked item (new PR, merged, closed, API changed), update `status.json`, run `tools/status.py --write` and commit.

7. Need a Toit checkout or firmware with every open change? Use the assembled branches (`pending/all`, or `pending/nebenuhr` with the BLE host) described in `docs/assembling.md`; don't merge PR branches by hand.
8. A stack is stale (`tools/status.py` shows missing commits): run `tools/assemble.py <stack>`, resolve conflicts as `docs/assembling.md` describes for that stack, build and test, then `tools/assemble.py <stack> --push`. Document every new conflict resolution in `docs/assembling.md`. Never force-push an assembled branch unless the user asks.
9. Questions and news for Florian (maintainer of Toit) go to `FLORIAN.md`, not to the user. Keep it short: remove what is done or answered, and update the date. Post new questions as a comment in issue 1 too, because that notifies him; collect them instead of posting one by one. Check that issue for answers before you start work. This repository is public: never mention unpublished security problems, local paths, hosts or credentials here.

Details: [docs/migration.md](docs/migration.md), [docs/assembling.md](docs/assembling.md).
