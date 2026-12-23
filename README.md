# claude-skills

Claude Code skills I use across several projects, kept here so they can be installed on any machine.

| Skill | What it does |
| --- | --- |
| [`init-guardrails`](skills/init-guardrails/SKILL.md) | Installs the agent guardrails into a project: hooks, deny rules, review subagents, the `create-worktree` / `implement` / `update-branch` skills, agent docs and the CLAUDE.md workflow. |

## Installation

```
/plugin marketplace add legomolina/claude-skills
/plugin install legomolina-skills@legomolina-skills
```

Skills are namespaced with the plugin prefix (`/legomolina-skills:init-guardrails`). To get updates: `/plugin marketplace update legomolina-skills`.

## Adding or changing a skill

1. Create or edit `skills/<name>/SKILL.md` (with its `name` and `description` frontmatter) and the files it uses.
2. Try it without installing anything: `claude --plugin-dir ~/Projects/claude-skills`.
3. If it is new, add it to the table above. Bump `version` in `.claude-plugin/plugin.json` (without it, `marketplace update` may not pick up the changes), then commit and push.

Skills that belong to a single project (such as `release` in `cv`) stay in that project's `.claude/skills/`.

## License

MIT. Some `init-guardrails` templates are based on [mattpocock/skills](https://github.com/mattpocock/skills) (MIT, © 2026 Matt Pocock).
