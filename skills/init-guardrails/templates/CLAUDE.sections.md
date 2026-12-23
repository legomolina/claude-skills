<!--
Sections the init-guardrails skill merges into the project's CLAUDE.md.
Each `## ` heading is one section: add it when CLAUDE.md has no section on that
subject, and merge its bullets into the existing one otherwise. Keep the
project's own rules; these add to them.
-->

## Testing

- Test-quality lint rules reject tests that cannot fail (no assertions, `expect(<literal>)`, conditional or skipped tests). Fix the test, never the rule.
- Expected values come from the spec or worked examples, never recomputed the way the code does.
<!-- if:mutation -->
- Mutation tests (`{{RUN}} mutation`) change {{MUTATION_SCOPE}} in small ways and check that a test catches each change. A surviving mutant is a behaviour no test pins down: add the missing test, or, when the mutant cannot change behaviour (an equivalent mutant), leave it.
<!-- end:mutation -->

## Workflow

Trunk-based development. Never commit directly to `{{MAIN}}`.

1. Branch from an up-to-date `{{MAIN}}`: `feat/<short-name>`, `fix/<short-name>` or `chore/<short-name>`.
2. Keep branches small and short-lived: one issue, one PR.
3. Use Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`).
4. Open a PR that links its issue (`Closes #<n>`).
   Run `git push` as a command of its own, never chained with `&&`, `|` or `;`: the deny rules that block pushes to `{{MAIN}}` match the whole command line, so `git push … && gh pr create --base {{MAIN}}` is refused. Then run `gh pr create` separately; `{{MAIN}}` is the default base.
   Once a branch is on GitHub it is never rebased: bring it up to date with `{{MAIN}}` through `/update-branch`, which merges `origin/{{MAIN}}` and pushes without force.
5. A PR merges only when CI is green; if it fails, read the failing job's log (`gh run view --log-failed`) and fix the cause.
6. PRs are squash-merged; the branch is deleted after merging.

## Definition of Done

A change is done only when all of these hold:

- {{CHECKS_CMDS}} pass.
<!-- if:e2e -->
- For any UI change, `{{E2E_PLAIN}}` passes.
<!-- end:e2e -->
- New or changed logic is covered by tests written test-first, asserting on behaviour through public interfaces.
<!-- if:mutation -->
- When {{MUTATION_SCOPE}} changes, `{{RUN}} mutation` passes, and every new surviving mutant is either killed by a new test or recognised as equivalent.
<!-- end:mutation -->
- Code, comments, docs, commits and PR descriptions are in English.

Claude Code hooks (`.claude/hooks/`) enforce part of this automatically: every edited file is formatted and linted, and you cannot finish a turn while {{CHECKS_CMDS}} fail. When a hook reports a problem, fix the cause; never weaken a test, a lint rule or a hook to get past it.

## Agent skills

If you are asked to use a skill, command or subagent you cannot find or load, stop and say so. Do not carry on with your own version of it.

### Review before a PR

Run these before opening a PR, in parallel when both apply, and address their findings:

- `test-reviewer` subagent: the PR adds or changes tests.
<!-- if:ui -->
- `a11y-auditor` subagent: the PR changes UI (needs the dev server running).
<!-- end:ui -->
- `mattpocock-skills:code-review` skill: every PR (standards + spec fidelity).

### Guardrails

When you add, change or remove a rule, hook, check or agent, record it in `docs/agents/guardrail-log.md`.

### Issue tracker

Issues are tracked in GitHub Issues ({{OWNER_REPO}}) via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default canonical labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

<!-- if:github-agent -->
Adding `ready-for-agent` starts `@claude` on the issue on GitHub once nothing blocks it, and marks it `in-progress`; to work on an issue locally, assign it first (`/create-worktree` does). Add an issue's blocking edges before its `ready-for-agent` label, never after.
<!-- end:github-agent -->
Every issue that gets `ready-for-agent` also gets exactly one model label, `model:sonnet` or `model:opus`, chosen by the table in `docs/agents/triage-labels.md`. When proposing tickets (e.g. in `to-tickets`), show each one's model so the owner can change it before publishing.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.

### Roadmap

`docs/roadmap.md` lists what to build next, in order. When asked what to work on, start there; an item becomes a GitHub issue when it is picked up.
