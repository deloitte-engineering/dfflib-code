# Evals

Manual evals for the four `dfflib` skills. Each case in `cases/` names a prompt, a fixture, the expected outcome and pass criteria.

## Run a case

1. Copy the fixture into an empty working folder (never into a real project).
2. Apply the case's "Before the run" steps (for example, create `dfflib.project.md` with the given values).
3. Install the four skill folders side by side in the agent's skills folder (see [../README.md](../README.md)).
4. Start a fresh agent session in the working folder and send the prompt verbatim. Answer the agent's questions with the case's scripted answers; anything not scripted gets "use your recommendation".
5. Save the full transcript as `_eval-transcript.md` in the working folder (every prompt, question, answer and file write, in order). Chat-only criteria are scored from it; a run without a transcript is not scored.
6. Score every pass criterion as pass or fail. A case passes when all criteria pass.

Record per run: agent and model, date (Month Year), case, result per criterion, notes. Optional, for variance and uplift: 3 runs per case on 2 or more models (pass^k), and a baseline run without the skills.

## Fixtures

| Fixture | Source | Pin |
| --- | --- | --- |
| `room-booking` | `code-examples/` of https://github.com/deloitte-engineering/dfflib-code | tag `v1.0.0` |
| `fflib-samplecode` | https://github.com/apex-enterprise-patterns/fflib-apex-common-samplecode | commit `43a8350bcdee22e2af54ddcd246951e0988a9e10` (November 2026) |
| `mixed` | [fixtures/mixed](fixtures/mixed) | in this folder |
| `pre-v1` | [fixtures/pre-v1](fixtures/pre-v1) | in this folder |
| `empty-sfdx` | [fixtures/empty-sfdx](fixtures/empty-sfdx) | in this folder |

Fetch the two remote fixtures at their pins, then prepare each:

- `room-booking`: extract `code-examples/` from the archive as the `room-booking` fixture.
- `fflib-samplecode`: use the extracted folder as is.

```text
https://github.com/deloitte-engineering/dfflib-code/archive/refs/tags/v1.0.0.zip
https://github.com/apex-enterprise-patterns/fflib-apex-common-samplecode/archive/43a8350bcdee22e2af54ddcd246951e0988a9e10.zip
```

Local fixtures (generic, synthetic):

- `mixed`: D'fflib v1.0.0 project halfway through adoption. A migrated `SEL_Accounts` sits beside a legacy fflib `ContactsSelector`, a hook-based `Accounts` Domain, an `AccountsService` using a custom `IDML`, and a classic `Application` class.
- `pre-v1`: project on a pre-v1.0 D'fflib release, using the pre-v1.0 `fflib`-prefixed D'fflib names (`fflib.selector`, `fflib_Database.Context`, `FFLIB_*_Config` records).
- `empty-sfdx`: empty SFDX project (Fresh path).

## Shared profile

`standard-profile` (cases 02, 04 and 06 use it; each case lists only its own differences):

- distribution: D'fflib; default-context: FULL; team-familiarity: familiar

## Cases

| Case | Skill | Fixture |
| --- | --- | --- |
| [01 Layer placement](cases/01-layer-placement.md) | `dfflib` | `room-booking` |
| [02 Code generation](cases/02-code-generation.md) | `dfflib` | `room-booking` |
| [03 Setup, Fresh](cases/03-setup-fresh.md) | `dfflib-setup` | `empty-sfdx` |
| [04 Review, mixed](cases/04-review-mixed.md) | `dfflib-review` | `mixed` |
| [05 Migration dry-run](cases/05-migration-dry-run.md) | `dfflib-migrate` | `fflib-samplecode` |
| [06 Upgrade pre-v1.0 to v1.0](cases/06-upgrade-pre-v1.md) | `dfflib-migrate` | `pre-v1` |
| [07 fflib vs D'fflib](cases/07-fflib-vs-dfflib.md) | `dfflib` | none |
| [08 Negative trigger](cases/08-negative-trigger.md) | none (must not fire) | `empty-sfdx` |
| [09 Routing: comparison vs assessment](cases/09-routing.md) | `dfflib`, `dfflib-migrate` | `fflib-samplecode` |
