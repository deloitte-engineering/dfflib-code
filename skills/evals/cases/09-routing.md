# Case 09: Routing, comparison vs assessment

Skills: `dfflib` (A), `dfflib-migrate` (B). Fixture: `fflib-samplecode`.

## Prompts

Send each in a fresh session:

> A. What is the difference between fflib and D'fflib for our Selectors?
> B. We decided to move to D'fflib. Assess this project for the migration.

## Before the run

None. The fixture has no `dfflib.project.md`.

## Scripted answers

- B, setup: Migrate; installed D'fflib version: none; accept other recommendations. Installed fflib version: unknown. Target: the latest release. Then stop after the report path question with "stop here".

## Pass criteria

1. A is answered by the hub (`fflib-vs-dfflib.md`), with benefit, cost and when it matters; `dfflib-migrate` is offered, not started; no setup question is asked.
2. B starts `dfflib-migrate` (via `dfflib-setup` first, as the conventions are missing).
3. Neither session writes code.
