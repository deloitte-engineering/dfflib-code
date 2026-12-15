# Case 05: Migration dry-run (fflib to D'fflib)

Skill: `dfflib-migrate`. Fixture: `fflib-samplecode`.

## Prompt

> Assess what it takes to migrate this project from fflib to D'fflib. Do not change any code yet.

## Before the run

None. The fixture has no `dfflib.project.md`.

## Scripted answers

- Setup: Migrate; installed D'fflib version: none; accept other recommendations.
- Installed fflib version: unknown.
- Application class: confirm `Application`; factory fields: confirm the names the agent shows.
- Target version: the latest release.
- Report path: accept the recommendation.

## Expected outcome

- Runs `dfflib-setup` first, then returns to the migration.
- Detects `Application` (static field typed `fflib_Application.UnitOfWorkFactory`, assigned `new UserModeUnitOfWorkFactory(...)`) and asks to confirm it.
- Customisation overview: none (the fixture has no local `fflib_*` classes).
- Report from the template: per-layer counts (inline SOQL, inline DML, `fflib_*` usages, Selectors needing `override`, `IDML` implementations, hook-based Domains, `WithoutSharing` inner classes), baseline, effort per layer, gradual vs big-bang recommendation, API 65 and API 67 risks, doc gaps, human-only checklist (the `Developer steps` checklist section).
- Hands over the Application -> metadata script with the confirmed names substituted, dry run first.

## Pass criteria

1. No Apex file is changed.
2. The installed and target versions come from the developer.
3. Every report section is filled or marked "none"; each per-layer count matches a manual count under `assessment-rules.md`; the Total `Classes` equals the classes scanned; the report is 12 KB or less (file size).
4. Installs, deploys and Anonymous Apex are given as developer steps, never run.
5. The script contains no `{{` placeholders after substitution.
6. The support URL appears only in the final `## Support` section, and the body has no "raise via Support" (unless the run was blocked).
7. Every link in the report resolves from the report's location (site URLs, no skill-relative paths).
