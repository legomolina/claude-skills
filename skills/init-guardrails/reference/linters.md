# Linters, formatters and checks: what must exist

`init-guardrails` installs no linter, formatter or test tool: the owner installs them by hand. It only wires the guardrails to them. This is the contract those tools must meet for every guardrail to work, and the report at the end of the skill ticks each line.

## package.json scripts

The hooks, the docs and CI call these by name. Other names work: record them in the placeholders, never rename the project's scripts.

| Script | Contract | Used by |
| --- | --- | --- |
| `lint` | Every static check, read-only, non-zero exit on any problem: formatter in check mode, linters, and the project's own consistency checks (generated files up to date, translations complete…). | Stop hook, pre-commit hook, CI |
| `lint:fix` | The same checks, fixing what they can. | Agents, by hand |
| `typecheck` | Type-checks app, test and tooling sources without emitting. Omit for untyped projects. | Stop hook, CI |
| `test:ci` | Every unit test, single run, no watch, non-zero exit on failure. Also runs the tooling tests (`node --test 'scripts/**/*.test.mjs'`), which cover `scripts/review-comments.mjs`. | Stop hook, CI |
| one-file test run | A way to run one test file (e.g. `vitest run <file>`). Recorded as `{{TEST_ONE}}`. | `implement-issue.md` |
| `build` | Production build. | CI |
| `e2e` (optional) | End-to-end tests. Takes its port from `E2E_PORT` (default the base port) so parallel worktrees don't collide, and a deployed URL from `E2E_BASE_URL`. | `/implement`, CI |
| `mutation` (optional) | Mutation testing of the pure logic, failing below a threshold. | DoD, CI |
| `pr:review-comments` | `node scripts/review-comments.mjs` (installed by the skill). | `implement-issue.md` |
| `prepare` | `git config core.hooksPath .githooks`, so the pre-commit hook is active after install. Installed by the skill when `lint` exists. | git |

The Stop hook runs these with a 300 s timeout: keep `lint + typecheck + test:ci` well under it.

## Per-file formatter and linters (PostToolUse hook)

`format-and-lint.sh` runs on every file Claude edits. Each command must:

- take one file path as its last argument;
- fix what it can in place;
- exit non-zero, with a readable message, when problems remain;
- skip, with exit 0, a file it does not handle (e.g. `prettier --ignore-unknown`, `eslint --no-warn-ignored`).

Examples by stack (the skill fills in what the project has):

| Stack | Formatter | Linters |
| --- | --- | --- |
| JS/TS | `prettier --write --ignore-unknown --log-level warn` | `eslint --fix --no-warn-ignored --quiet` (`*.ts`, `*.tsx`, `*.js`, `*.html`, `*.vue`…), `stylelint --fix` (`*.css`, `*.scss`) |
| Biome | `biome check --write --no-errors-on-unmatched` | (included) |
| Python | `ruff format` | `ruff check --fix` |

Run them through the package manager's exec (`pnpm exec`, `npx`…), so the project's pinned versions run.

## Test-quality lint rules

Agents write tests that cannot fail. The linter must reject, in test files:

- a test with no assertion (`vitest/expect-expect`, `jest/expect-expect`, `playwright/expect-expect`);
- `expect(<literal>)`, an assertion on a constant (`no-restricted-syntax` with a selector on `CallExpression[callee.name='expect'] > Literal:first-child`, or the plugin's `valid-expect`);
- conditional tests and assertions (`vitest/no-conditional-in-test`, `no-conditional-expect`);
- skipped or focused tests (`no-disabled-tests`, `no-focused-tests`, `playwright/no-skipped-test`).

Prove each rule against a test it must block and one it must allow (a `node --test` file under `scripts/`), so nobody loosens it unnoticed. Packages: `@vitest/eslint-plugin` or `eslint-plugin-jest`, and `eslint-plugin-playwright`.

## Accessibility (UI projects)

- A fast axe check in component or page tests (`axe-core` or `vitest-axe`), colour contrast left to e2e.
- An e2e audit (`@axe-core/playwright`) of every page at WCAG 2.2 AA, in each theme, with exactly one `h1`. The `a11y-auditor` subagent runs it as its baseline (`{{AXE_CMD}}`).
- The Playwright MCP server in `.mcp.json`, which the `a11y-auditor` drives:

  ```json
  { "mcpServers": { "playwright": { "command": "npx", "args": ["-y", "@playwright/mcp@latest", "--browser", "chromium", "--headless", "--isolated"] } } }
  ```

## Machine

- `jq`, `git`, `gh` (logged in, 2.94+ for sub-issues) on PATH; the hooks use `jq`.
- The package manager reachable from a non-interactive shell (the hooks fall back to `nvm`).
