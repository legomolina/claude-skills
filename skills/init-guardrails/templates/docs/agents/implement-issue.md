# Implementing an issue

The steps for taking one issue to a PR. <!-- if:github-agent -->Two entry points follow them:

- **`@claude` on GitHub**: `.github/workflows/claude.yml` points here. Nothing there runs in the background, and the run ends when you end your turn: never end it to wait for a subagent, a command or CI. It starts on an `@claude` comment, or by itself when the issue becomes ready (`.github/workflows/claude-ready.yml`, see `docs/agents/triage-labels.md`); then nobody is watching, so its request says to report on the issue.
- **`/implement <n>` locally**: `.claude/skills/implement/`, in a worktree of its own (it creates one with the `/create-worktree` steps when run from the main checkout). It owns port {{BASE_PORT}} + n.

Where the two differ, the step says so. Anything the request adds or changes wins over these steps.<!-- end:github-agent --><!-- if:local-only -->The entry point is `/implement <n>` (`.claude/skills/implement/`), in a worktree of its own (it creates one with the `/create-worktree` steps when run from the main checkout). It owns port {{BASE_PORT}} + n. Anything the request adds or changes wins over these steps.<!-- end:local-only -->

1. Read the issue with its comments (`gh issue view <n> --comments`) and everything it points at: its parent issue, linked designs, the ADRs in `docs/adr/` and `GLOSSARY.md`. Stop and say why when an open issue still blocks it.
2. Build it with the `mattpocock-skills:tdd` skill. For a bug or flaky behaviour, use `mattpocock-skills:diagnosing-bugs` first, and find the cause before changing code. Run single test files (`{{TEST_ONE}}`) while iterating. Use the `package.json` scripts, not ad-hoc binaries.
3. Meet every line of the Definition of Done in `CLAUDE.md`.<!-- if:mutation --> When {{MUTATION_SCOPE}} changes, that includes `{{RUN}} mutation`.<!-- end:mutation --><!-- if:ui --> UI work:
   - **Locally**: check it against the design in the browser<!-- if:e2e --> and run `{{E2E}}`<!-- end:e2e -->.
<!-- if:github-agent -->
   - **On GitHub**: leave the e2e run to CI, which step 6 waits for. There is no browser to check the design by eye.
<!-- end:github-agent -->
<!-- end:ui -->
4. Review before finishing, and fix what the reviews find:
   - the `test-reviewer` subagent, when you added or changed tests;
<!-- if:ui -->
   - the `a11y-auditor` subagent, when the UI changed, with the dev server URL (`{{DEV}}`, then pass `http://localhost:<port>`);
<!-- end:ui -->
   - the `mattpocock-skills:code-review` skill, always.
5. Commit with Conventional Commits. Run `git push` as a command of its own. Then open the PR with `gh pr create`, as its own command, with a title in Conventional Commits form and a body written with the `mattpocock-skills:pr` skill that starts with `Closes #<n>`.<!-- if:github-agent --> The automatic review (`claude-code-review.yml`) runs on it, and the owner reviews and merges it.<!-- end:github-agent -->
6. Watch CI with `gh pr checks <pr> --watch`.<!-- if:github-agent --> On GitHub, give it the Bash tool's longest timeout (10 minutes) and run it again when it times out before CI ends.<!-- end:github-agent -->
   - A red job: read `gh run view --log-failed`, fix the cause and push again.
   - The PR conflicts with `{{MAIN}}` or is behind it: follow `/update-branch`.
<!-- if:e2e -->
   - A green e2e job can still hide retried failures. Search its log for `flaky`, and treat each one as a failure to fix. When it predates this branch, report it instead.
<!-- end:e2e -->
<!-- if:github-agent -->
   - A red **Guardrail paths** check is not yours to fix: the PR changes a guardrail and waits for the owner's approval. Say so in the summary.
   - The automatic review (`claude-code-review.yml`, the `claude-review` check, which the watch waits for) posts its findings as inline comments, which `gh pr view --comments` does not show. Once it has finished, read them with `{{RUN}} pr:review-comments <pr>`, and any review summary with `gh pr view <pr> --comments`. Address every finding: fix it (test first, like any other change), or, when it is wrong or out of scope, say why in a PR comment (`gh pr comment`) that quotes it. Push the fixes and watch CI again. The review runs once per PR, so it does not review your fixes; the owner does.
<!-- end:github-agent -->
7. Finish with a summary:
   - what changed;
   - every acceptance criterion, ticked or explained;
   - the checks you ran and their results;
<!-- if:github-agent -->
   - each finding of the automatic review, one line each: fixed, or answered and why;
<!-- end:github-agent -->
   - the PR link;
   - anything you decided that the issue left open.

Done when the work is pushed, the PR is open with every check green<!-- if:github-agent --> (apart from a Guardrail paths check waiting for the owner)<!-- end:github-agent --> and no flaky test introduced by this branch,<!-- if:github-agent --> every finding of the automatic review fixed or answered,<!-- end:github-agent --> and every criterion and check is accounted for.
