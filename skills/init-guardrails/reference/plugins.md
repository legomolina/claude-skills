# Plugins: what must be installed

The installed docs and skills hand work to skills from the `mattpocock-skills` plugin. Without it, those steps point at nothing: `CLAUDE.md` tells the agent to stop when a named skill cannot be loaded, so the work halts instead of improvising.

## mattpocock-skills@claude-plugins-official

- **Install**: `/plugin install mattpocock-skills@claude-plugins-official` in a session, or `claude plugin install mattpocock-skills@claude-plugins-official` in a shell. `claude-plugins-official` is the official marketplace, known to Claude Code by default.
- **Enable for the project**: `.claude/settings.json` (installed by the skill) has `"enabledPlugins": { "mattpocock-skills@claude-plugins-official": true }`, so anyone who opens the project is offered it.
- **Check**: `claude plugin list` shows it with `Status: ✔ enabled`.
- **On GitHub**: `claude.yml` installs it on the runner itself (`plugin_marketplaces` + `plugins`, see `reference/ci.md` §3).

The skills the installed files name:

| Skill | Named in |
| --- | --- |
| `tdd`, `diagnosing-bugs` | `docs/agents/implement-issue.md`, step 2 |
| `code-review`, `pr` | `implement-issue.md`, steps 4–5; `CLAUDE.md`, "Review before a PR" |
| `domain-modeling`, `grill-with-docs`, `improve-codebase-architecture` | `docs/agents/domain.md` |
| `to-tickets`, `triage`, `wayfinder` | `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, `CLAUDE.md` |

`docs/agents/domain.md`, `issue-tracker.md` and `triage-labels.md` follow the layout the plugin's `setup-matt-pocock-skills` writes: they are the contract those skills read (labels, where issues live, where the glossary and ADRs are). Keep their headings when adapting them.
