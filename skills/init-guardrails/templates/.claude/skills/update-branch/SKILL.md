---
name: update-branch
description: Bring a pushed PR branch up to date with {{MAIN}} by merging origin/{{MAIN}} into it. Use when a PR has conflicts, is behind {{MAIN}}, or the user asks to update it.
argument-hint: '[pr-number]'
---

PR: `$ARGUMENTS`, or the PR of the current branch when empty.

A branch that is on GitHub is shared history: other sessions, review comments and CI runs point at its commits. It is updated by **merging** `origin/{{MAIN}}` into it and pushing on top, so every push is a plain `git push`. PRs are squash-merged, so the merge commit never reaches `{{MAIN}}`. (Rebasing is for a branch that has never been pushed; once it is on GitHub, merge.)

1. **Locate.** `gh pr view <pr> --json number,headRefName,mergeStateStatus,body`. Work in the worktree that has `headRefName` checked out (`git worktree list`); when this session is not in it, stop and name that folder. The working tree must be clean (`git status --short` empty). The port is {{BASE_PORT}} + n, where n is the `Closes #<n>` in the body or, without one, the worktree folder's `-<n>` suffix. Done when you are on the PR's branch with a clean tree and know the port.
2. **Merge.** `git fetch origin`, then `git merge --no-edit origin/{{MAIN}}`. When it prints `Already up to date.`, skip to step 6.
3. **Resolve.** For each conflicted file (`git diff --name-only --diff-filter=U`), read both sides (`git show :2:<file>` is this branch, `:3:<file>` is `{{MAIN}}`) and write the file that keeps the intent of both: every test from each side, `{{MAIN}}`'s formatting of lines this branch did not add, sections in the order the design shows. Then look past the markers: names, imports and helpers that `{{MAIN}}` added can clash with this branch's code without a textual conflict. Done when `grep -n '^<<<<<<<\|^=======$\|^>>>>>>>' <files>` finds nothing, then `git add` the files and `git commit --no-edit`.
4. **Check.** {{CHECKS_CMDS}}<!-- if:mutation -->; `{{RUN}} mutation` when the merge touched {{MUTATION_SCOPE}}<!-- end:mutation --><!-- if:e2e -->; `{{E2E}}` when it touched UI<!-- end:e2e -->. Fix what the combination broke in a new commit (`fix:` or `test:`). Done when all of them pass.
5. **Push.** `git push`, as a command of its own.
6. **Confirm.** `gh pr view <pr> --json mergeable,mergeStateStatus` shows `MERGEABLE` and no longer `DIRTY` or `BEHIND`. GitHub computes it after the push, so query again while it reads `UNKNOWN`. Then `gh pr checks <pr> --watch`: a red job means reading `gh run view --log-failed` and going back to step 4.

Done when the PR is mergeable, every check is green, and you have told the user which files conflicted and how each was resolved.
