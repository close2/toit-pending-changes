#!/usr/bin/env python3
"""Create or update an assembled branch ("stack") from status.json.

Usage:
  tools/assemble.py --list
  tools/assemble.py <stack-id> [--dir DIR] [--check] [--from-scratch] [--push]

A stack is a branch (for example `pending/all` of close2/toit) that merges a
list of source branches in a fixed order. This script:

  1. clones the stack's repository into DIR (default: work/<repo-name>, next
     to this repository's checkout) or reuses that clone,
  2. adds one remote per owner that a source comes from and fetches,
  3. checks out the stack branch from the fork (or, if it does not exist yet
     or --from-scratch is given, starts it at the stack's `base`),
  4. merges every source that has commits the branch does not contain, in
     the order of `merge`.

On a merge conflict it stops and leaves the conflict in the working tree.
Resolve it (docs/assembling.md describes the known conflicts of every
stack), commit, and run the script again; it continues with the next
source. `git rerere` is enabled in the clone so that a resolution recorded
once is reused automatically.

--check only reports which sources are missing commits; nothing is merged.
--push pushes the stack branch to the fork when all merges are done. Only
push after building and testing (docs/assembling.md, per stack).

Uses git and the standard library only. Remotes are https URLs; pushing
uses the GitHub CLI (`gh auth git-credential`) for credentials.
"""
import json, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def run(*args, cwd=None, check=True, capture=False):
    r = subprocess.run(args, cwd=cwd, text=True,
                       capture_output=capture)
    if check and r.returncode != 0:
        if capture:
            sys.stderr.write(r.stdout + r.stderr)
        sys.exit(f"failed: {' '.join(args)}")
    return r


def git(repo_dir, *args, check=True, capture=True):
    return run("git", *args, cwd=repo_dir, check=check, capture=capture)


def out(repo_dir, *args):
    return git(repo_dir, *args).stdout.strip()


def ref_of(source):
    """'owner:branch' -> 'owner/branch' (the remote-tracking ref)."""
    owner, branch = source.split(":", 1)
    return f"{owner}/{branch}"


def main():
    args = sys.argv[1:]
    data = json.load(open(os.path.join(ROOT, "status.json")))
    stacks = {s["id"]: s for s in data.get("stacks", [])}
    if not args or args[0] in ("-h", "--help"):
        print(__doc__)
        return
    if args[0] == "--list":
        for s in stacks.values():
            print(f"{s['id']:22} {s['repo']} @ {s['branch']}")
        return
    sid = args[0]
    if sid not in stacks:
        sys.exit(f"unknown stack '{sid}'; known: {', '.join(stacks)}")
    st = stacks[sid]
    check_only = "--check" in args
    push = "--push" in args
    scratch = "--from-scratch" in args
    repo = st["repo"]
    fork_owner, name = repo.split("/")
    work = os.path.join(os.path.dirname(ROOT), "work", name)
    if "--dir" in args:
        work = os.path.abspath(args[args.index("--dir") + 1])

    if not os.path.isdir(os.path.join(work, ".git")):
        os.makedirs(os.path.dirname(work), exist_ok=True)
        run("git", "clone", "--origin", fork_owner, f"https://github.com/{repo}.git", work)
    git(work, "config", "rerere.enabled", "true")
    git(work, "config", "rerere.autoupdate", "true")

    # Every owner that appears in base or merge becomes a remote named after
    # the owner, pointing at the repository with the same name. Upstream
    # repositories with a different name (toitware/mqtt for close2/mqtt) are
    # covered by `upstream_repo` in the stack or the default below.
    owners = {s.split(":", 1)[0] for s in st["merge"] + [st["base"]]}
    upstream_names = st.get("remote_repos", {})
    remotes = set(out(work, "remote").split())
    for owner in sorted(owners | {fork_owner}):
        url = f"https://github.com/{upstream_names.get(owner, owner + '/' + name)}.git"
        if owner not in remotes:
            git(work, "remote", "add", owner, url)
    for owner in sorted(owners | {fork_owner}):
        print(f"fetching {owner} ...")
        git(work, "fetch", "--quiet", "--no-tags", owner)

    remote_stack = f"{fork_owner}/{st['branch']}"
    has_remote_stack = git(work, "rev-parse", "--verify", "--quiet", remote_stack, check=False).returncode == 0

    if check_only:
        target = remote_stack if has_remote_stack else ref_of(st["base"])
        stale = False
        for src in st["merge"]:
            n = int(out(work, "rev-list", "--count", f"{target}..{ref_of(src)}"))
            print(f"{'ok   ' if n == 0 else 'STALE'} {src}: {n} commit(s) missing")
            stale = stale or n > 0
        sys.exit(1 if stale else 0)

    if git(work, "diff", "--quiet", "HEAD", check=False).returncode != 0 or \
            os.path.exists(os.path.join(work, ".git", "MERGE_HEAD")):
        if os.path.exists(os.path.join(work, ".git", "MERGE_HEAD")):
            sys.exit("A merge is in progress in " + work + ": resolve and commit it, then run again.")
        sys.exit("The clone " + work + " has uncommitted changes; commit or discard them first.")

    current = out(work, "rev-parse", "--abbrev-ref", "HEAD")
    if current != st["branch"] or scratch:
        start = ref_of(st["base"]) if (scratch or not has_remote_stack) else remote_stack
        git(work, "checkout", "--quiet", "-B", st["branch"], start)
        print(f"checked out {st['branch']} at {start}")
    elif has_remote_stack:
        # Continue local work; pick up commits pushed by others first.
        if git(work, "merge-base", "--is-ancestor", remote_stack, "HEAD", check=False).returncode != 0:
            git(work, "merge", "--quiet", "--ff-only", remote_stack)

    before = out(work, "rev-parse", "HEAD")
    for src in st["merge"]:
        ref = ref_of(src)
        if git(work, "merge-base", "--is-ancestor", ref, "HEAD", check=False).returncode == 0:
            print(f"up to date  {src}")
            continue
        n = out(work, "rev-list", "--count", f"HEAD..{ref}")
        print(f"merging     {src} ({n} new commit(s))")
        r = git(work, "merge", "--no-edit", "-m", f"Merge {src} into {st['branch']}", ref, check=False)
        if r.returncode != 0:
            conflicted = out(work, "diff", "--name-only", "--diff-filter=U")
            if not conflicted:
                # rerere resolved everything; finish the merge.
                git(work, "commit", "--no-edit")
                print("            (conflicts resolved by rerere)")
                continue
            print(f"\nCONFLICT while merging {src} into {st['branch']} in {work}:")
            for f in conflicted.splitlines():
                print(f"  {f}")
            print(f"\nSee docs/assembling.md, section '{sid}'. Resolve, `git add`, `git commit`,"
                  f" then run `tools/assemble.py {sid}` again.")
            sys.exit(2)
    after = out(work, "rev-parse", "HEAD")
    if before == after:
        print(f"\n{st['branch']} already contains all sources.")
    else:
        print(f"\n{st['branch']} updated ({before[:9]} -> {after[:9]}). Build and test it"
              f" (docs/assembling.md, section '{sid}') before pushing.")
    if push:
        # The remotes are https URLs; let the GitHub CLI provide credentials.
        git(work, "-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential",
            "push", fork_owner, f"{st['branch']}:{st['branch']}", capture=False)
        print(f"pushed {st['branch']} to {fork_owner}")


main()
