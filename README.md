# claude-skills

Skills de Claude Code que uso en varios proyectos, guardadas aquí para poder instalarlas en cualquier máquina.

| Skill | Qué hace |
| --- | --- |
| [`init-guardrails`](skills/init-guardrails/SKILL.md) | Instala en un proyecto los guardrails para agentes: hooks, reglas deny, subagentes de revisión, las skills `create-worktree` / `implement` / `update-branch`, docs de agentes y el flujo de CLAUDE.md. |

## Instalación

```
/plugin marketplace add legomolina/claude-skills
/plugin install legomolina-skills@legomolina-skills
```

Las skills quedan con el prefijo del plugin (`/legomolina-skills:init-guardrails`). Para recibir cambios: `/plugin marketplace update legomolina-skills`.

## Añadir o cambiar una skill

1. Crea o edita `skills/<nombre>/SKILL.md` (con su frontmatter `name` y `description`) y los ficheros que use.
2. Pruébala sin instalar nada: `claude --plugin-dir ~/Projects/claude-skills`.
3. Si es nueva, añádela a la tabla de arriba. Sube `version` en `.claude-plugin/plugin.json` (sin eso, `marketplace update` puede no traer los cambios), haz commit y push.

Las skills propias de un solo proyecto (como `release` en `cv`) se quedan en el `.claude/skills/` de ese proyecto.

## Licencia

MIT. Algunas plantillas de `init-guardrails` se basan en [mattpocock/skills](https://github.com/mattpocock/skills) (MIT, © 2026 Matt Pocock).
