# D'fflib agent skills

Tool-agnostic agent skills (open Agent Skills format) that make an AI agent a D'fflib expert for Salesforce Apex: layer placement, code generation with tests and metadata, project conventions, fflib vs D'fflib, migration and upgrades, and review.

Pinned to D'fflib 1.0.0 (API 68.0).

## Skills

| Skill | Purpose |
| --- | --- |
| `dfflib` | Hub (this folder): layer placement, code generation, fflib vs D'fflib. Holds all `references/`. |
| `dfflib-setup` | Detects and records project conventions in `dfflib.project.md`. |
| `dfflib-migrate` | fflib -> D'fflib migration and D'fflib upgrades: report, batch plan, edits. |
| `dfflib-review` | Review against D'fflib layer rules and API usage (Must / Should / Could). |

The spokes require `dfflib` installed alongside: they link `../dfflib/references/`.

## Install

Copy the four skill folders side by side into your agent's skills folder.

## Agents without skill support

Add this to the repository's `AGENTS.md` (or the tool's equivalent instructions file), with the path adjusted:

```markdown
## Salesforce Apex: D'fflib
For Apex layer placement, fflib or D'fflib code, migration, upgrades or review, read `<skills-folder>/dfflib/SKILL.md` and follow it.
```

## Licence

See `NOTICE` in this folder.
