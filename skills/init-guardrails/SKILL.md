---
name: init-guardrails
description: Install the agent guardrails (Claude Code hooks, deny rules, review subagents, worktree/implement/update-branch skills, agent docs, CLAUDE.md workflow and Definition of Done) into the current project. Linters and CI are left to the owner, with a reference of what they must provide.
disable-model-invocation: true
argument-hint: '[path to the project, default the current one]'
---

Project: `$ARGUMENTS`, or the current working directory. Everything this skill installs comes from `templates/` next to this file; the references `reference/linters.md`, `reference/ci.md` and `reference/plugins.md` describe what the owner sets up by hand. The skill never installs a linter, formatter, test tool, plugin or workflow, never commits, and never pushes: the owner reviews the result first.

## 1. Survey

Read the project and fill the **placeholder table** below, one value per row, or mark a row absent. Look at: `git remote -v` (owner/repo), the default branch (`gh repo view --json defaultBranchRef` or `git symbolic-ref refs/remotes/origin/HEAD`), the lockfile and `packageManager` field, `package.json` scripts and devDependencies, the existing `CLAUDE.md`, `.claude/`, `.githooks/`, `.mcp.json`, `docs/agents/`, `.gitignore`, and the dev server's default port. Check the plugins in `reference/plugins.md` with `claude plugin list`: each one installed and enabled, or missing.

Then decide each **option**:

- `ui`: the project renders pages a person operates (installs `a11y-auditor` and the UI lines).
- `e2e`: an end-to-end suite exists or is planned.
- `mutation`: mutation testing exists or is planned; record its scope (e.g. `` `*.calc.ts` ``).
- `github-agent` or `local-only`: whether `@claude` on GitHub will implement issues (workflows from `reference/ci.md`, sections 2–5). Exactly one of the two.

Done when every placeholder has a value or is marked absent, every plugin is known to be installed or missing, and every option is decided or written down as a question for step 2.

| Placeholder | Meaning | Example |
| --- | --- | --- |
| `{{PM_BIN}}` | package manager binary | `pnpm` |
| `{{RUN}}` | runs a package.json script | `pnpm` · `npm run` · `yarn` · `bun run` |
| `{{INSTALL}}` | frozen install | `pnpm install --frozen-lockfile` · `npm ci` |
| `{{MAIN}}` | default branch | `main` |
| `{{OWNER_REPO}}` | GitHub repo | `owner/name` |
| `{{CHECKS}}` | Definition of Done scripts, space-separated, run by the Stop hook | `lint typecheck test:ci` |
| `{{CHECKS_HUMAN}}` | the same, for the hook's status message | `lint, typecheck, tests` |
| `{{CHECKS_CMDS}}` | the same as inline code | `` `pnpm lint`, `pnpm typecheck` and `pnpm test:ci` `` |
| `{{ALLOW_SCRIPTS}}` | one `Bash({{RUN}} <script>)` entry per check, fix and build script, plus `Bash({{RUN}} pr:review-comments *)` | `"Bash(pnpm lint)", "Bash(pnpm lint:fix)", …` |
| `{{TEST_ONE}}` | run one test file | `pnpm vitest run <file>` |
| `{{TEST_GLOBS}}` | test paths for `git diff`, quoted | `'*.spec.ts' 'e2e/**'` |
| `{{BASE_PORT}}` | dev server port; a worktree uses base + issue number | `4200` · `5173` · `3000` |
| `{{DEV}}` | start the dev server on `<port>` | `pnpm start --port <port>` |
| `{{E2E}}` / `{{E2E_PLAIN}}` | e2e on a worktree's port / plain | `E2E_PORT=<port> pnpm e2e` / `pnpm e2e` |
| `{{MUTATION_SCOPE}}` | what mutation testing covers | `` `*.calc.ts` `` |
| `{{AXE_SPEC}}` / `{{AXE_CMD}}` / `{{ROUTES_HINT}}` | the e2e axe audit, the command that runs it on a URL, where routes are listed | `e2e/accessibility.spec.ts` / `E2E_BASE_URL=<url> pnpm exec playwright test e2e/accessibility.spec.ts` / `` the router config `` |
| `{{IGNORED_PATHS}}` | generated or vendored paths, a shell `case` pattern | `node_modules/* \| dist/* \| coverage/*` |
| `{{FORMAT_LINE}}` / `{{LINT_CASES}}` | the per-file formatter and linters, as `run <name> <cmd…>` lines (see `reference/linters.md`) | `run Prettier pnpm exec prettier --write --ignore-unknown --log-level warn` / `  *.ts \| *.html) run ESLint pnpm exec eslint --fix --no-warn-ignored --quiet ;;` |
| `{{TODAY}}` / `{{INSTALLED_SUMMARY}}` | today's date / one sentence naming what was installed | |

## 2. Plan and confirm

Show the owner, in one message: the options and their evidence, the placeholder values, every file to create, every existing file to merge into (with what changes), and the open questions from step 1, and each missing plugin with its install command from `reference/plugins.md` (the installed docs depend on it, so the owner installs it before using them). Ask with `AskUserQuestion` only what the survey left open.

Done when the owner has approved the plan; their changes win over the defaults here.

## 3. Install

Copy each file under `templates/` to the same path in the project, then:

- **Placeholders**: replace every `{{…}}`. A placeholder whose row is absent takes its line or sentence with it.
- **Option blocks**: `<!-- if:x -->…<!-- end:x -->` keeps its content, markers removed, when option `x` holds, and is deleted with its content otherwise. Leave no marker behind.
- **Existing files**: merge, never overwrite. `.claude/settings.json`: add the hooks, `enabledPlugins`, and the allow and deny entries that are missing, keeping the project's. `CLAUDE.md`: merge `templates/CLAUDE.sections.md` section by section (its header comment says how) and drop the comment; create `CLAUDE.md` when it is missing. Any other file that already exists: show the difference and ask.
- **Skipped pieces**: no formatter and no linter → leave out `format-and-lint.sh` and its `PostToolUse` entry. No `lint` script → leave out `.githooks/pre-commit` and the `prepare` script. Not `ui` → leave out `.claude/agents/a11y-auditor.md`.
- **package.json**: add `"pr:review-comments": "node scripts/review-comments.mjs"`, and `"prepare": "git config core.hooksPath .githooks"` when the pre-commit hook is installed (when `prepare` exists, append with `&&`). Run `git config core.hooksPath .githooks` once.
- **.gitignore**: add `.claude/settings.local.json` and `.claude/worktrees/` when missing.
- `chmod +x` the hooks, `.githooks/pre-commit` and `setup-worktree.sh`.
- Leave `GLOSSARY.md` and `docs/adr/` uncreated: `docs/agents/domain.md` has them made lazily.

Done when every planned file exists in the project and `grep -rn '{{\|<!-- if:\|<!-- end:' CLAUDE.md .claude .githooks docs scripts` finds nothing the skill wrote.

## 4. Labels

Offer to create the labels listed at the end of `reference/ci.md` that `gh label list` does not show (`gh label create <name> --color <hex> --description <text>`). It changes the GitHub repository, so ask first, and skip this step when the owner declines.

Done when each missing label is created or the owner declined.

## 5. Verify

- `bash -n` on every installed shell script; `jq . .claude/settings.json`.
- PostToolUse hook: `echo '{"tool_input":{"file_path":"<abs path of an installed .md>"}}' | .claude/hooks/format-and-lint.sh` exits 0.
- Stop hook: `echo '{"session_id":"init-guardrails","cwd":"'"$PWD"'"}' | .claude/hooks/verify.sh`. Exit 0 means the checks pass; exit 2 with the failing check's output is the hook working on a project that is red, which goes in the report, not fixed here.
- `node --test scripts/review-comments.test.mjs` passes.

Done when every line above has a result to report.

## 6. Report

Tell the owner, and stop there:

1. **Installed**: each file, created or merged.
2. **Linters checklist**: every line of `reference/linters.md`, ✅ present or ❌ missing, with what to install for each ❌.
3. **Plugins checklist**: every plugin in `reference/plugins.md`, ✅ installed and enabled or ❌ missing, with its install command for each ❌.
4. **CI checklist**: every section of `reference/ci.md` that applies to the chosen options, ✅ or ❌, and the repository settings that cannot be read from here marked "check by hand".
5. **Verify results** from step 5.
6. Next steps: review the diff (`git status`, `git diff`), then commit it on a `chore/` branch.

Done when every installed file and every checklist line is in the report.
