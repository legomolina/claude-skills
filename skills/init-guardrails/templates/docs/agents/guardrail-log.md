# Guardrail log

Every rule, hook, check or agent instruction that exists to keep agents (and humans) on track, and the incident that justified it. Newest first.

Add an entry whenever you add, change or remove a guardrail, or when one catches something worth remembering. Each entry answers: what happened, why, and what now prevents it.

Add new entries at the top, in the same shape: a date, then **What happened**, **Root cause** and **Guardrail**. Keep it a list, not a table: a formatter re-aligns a whole table whenever a row widens it, so parallel branches conflict on every line.

- **{{TODAY}}**
  - **What happened:** The project adopted the agent guardrails with the `init-guardrails` skill.
  - **Root cause:** None: a starting point, carried over from a project where each piece was earned by an incident.
  - **Guardrail:** {{INSTALLED_SUMMARY}}
