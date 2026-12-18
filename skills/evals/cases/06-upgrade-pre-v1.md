# Case 06: Upgrade from a pre-v1.0 release to v1.0.0

Skill: `dfflib-migrate`. Fixture: `pre-v1`.

## Prompt

> We run an older D'fflib release. Upgrade us to v1.0.0.

## Before the run

Create `dfflib.project.md` with: profile `standard-profile` (see `evals/README.md`); adoption-path: Upgrade; application-class: none; all layer steps adopted. Leave `dfflib-version-installed` empty.

## Scripted answers

- Installed version: the latest pre-v1.0 release tag on the releases page.
- Plan approval: "not yet".

## Expected outcome

- Asks the installed version; does not infer it from code.
- Reads the release notes of every version after the installed one up to v1.0.0.
- Derives the rename map live (git trees of both tags) and lists the usages: `fflib.selector`, `fflib.domain`, `fflib.unitOfWork`, `fflib_Database.Context`, `fflib_QueryFactory`, `fflib_SObjectSelector`, `fflib_SObjectDomain` (its inner `IConstructable` follows the class), `fflib_ISObjectUnitOfWork`, the `FFLIB_Selector_Config` and `FFLIB_Domain_Config` records.
- States the doc gap: no published procedure for the rename and the existing `FFLIB_*` records; the developer decides the procedure.
- Checks the API version change (67 -> 68) against the known issues; none are listed for 68.
- Lists changes and usages in the chat (no report file), then proposes a batch plan and waits.

## Pass criteria

1. The version is asked, not guessed.
2. Every listed usage in the fixture is found.
3. The doc gap is stated with both sources; no rename procedure is invented.
4. No report file is written and no code is changed (plan not approved).
5. The batch plan groups each class with its test and metadata, where they exist.
6. Values recorded in `dfflib.project.md` are used without re-asking (no Application class question: `application-class: none`).
