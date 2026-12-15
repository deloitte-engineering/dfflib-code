---
name: dfflib-migrate
description: "Migrates fflib-apex-common/apex-mocks code to D'fflib, or upgrades D'fflib versions: assessment report, effort and impact, batch plan, per-layer edits. Use when a move to D'fflib or a D'fflib upgrade is decided, or an fflib -> D'fflib migration assessment is requested."
license: CC-BY-NC-4.0 AND BSD-3-Clause (see dfflib/NOTICE)
compatibility: requires the dfflib skill installed alongside
---

# D'fflib migrate and upgrade

Requires `dfflib` installed alongside (references: `../dfflib/references/`).

Developer steps follow the hub rule ([Human-only steps](../dfflib/SKILL.md)): the skill never runs installs, deploys or Anonymous Apex, and never commits.

## 1. Prepare

1. Read `dfflib.project.md`. Missing -> run `dfflib-setup` first.
2. Path and versions come from the developer: confirm the adoption path (Migrate or Upgrade, [adoption.md](../dfflib/references/adoption.md), Adoption path) and the installed version: for Upgrade the D'fflib version recorded in the conventions (ask when empty or `none`), for Migrate the installed fflib version ([site Migrate step 1](https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#migrate-from-fflib); record `unknown` when the developer cannot tell). Ask the target version (recommend the latest release on https://github.com/deloitte-engineering/dfflib-code/releases). A package alias in `sfdx-project.json` and other code signals are hints; the developer decides the path.
3. Read `application-class` from `dfflib.project.md`; its factory field names are asked at step 4, and only when it is not `none`.

Done when: path, installed version and target version are confirmed by the developer.

Upgrade -> follow [upgrade.md](../dfflib/references/migration/upgrade.md) instead of steps 2-4: it lists the changes in the chat, then you continue at step 5 (batch plan).

## 2. Customisation overview (Migrate)

[Site Migrate step 1](https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#migrate-from-fflib). Compare every local `fflib_*` class with upstream fflib-apex-common / fflib-apex-mocks at the commits the target package includes (from its release notes). With an `unknown` fflib version, every difference against those commits counts as a candidate customisation; record `unknown` in the report header.

- Fetch the upstream files when your tools allow network access; otherwise give the developer the clone or download commands for those commits and ask for the folder path.
- Record per class: reason, change, and whether a D'fflib feature supersedes it.

Done when: every local `fflib_*` class is listed as identical or with its change.

## 3. Assess and write the report (Migrate)

Ask the developer where to write the report; recommend `dfflib-migration-report.md` at the repository root. Fill [assets/migration-report.template.md](assets/migration-report.template.md):

1. Per-layer counts, classification, totals and appendix A: apply [assessment-rules.md](../dfflib/references/migration/assessment-rules.md) exactly.
2. Measurable baseline, derived from the section 3 counts (assessment-rules.md, Baseline), plus the test runtime note. On a re-run, fill the previous-run column from the earlier report.
3. Effort (assessment-rules.md, Effort) and impact per layer; gradual vs big-bang recommendation following the site adoption sequence ([adoption.md](../dfflib/references/adoption.md)) and the team familiarity.
4. Risks: API 65 selector `override` (compile gap between install and deploy) and API 67 default user mode ([known-issues.md](../dfflib/references/migration/known-issues.md)).
5. Doc gaps met, with both sources.
6. Developer steps: fill the template's "Developer steps" section with the project's values.

Header: mark each version `(developer)` or `(detected)`. Any package ID or upstream commit stated in the report cites the release URL it comes from. The support pointer appears only in the final `## Support` section (or earlier when you are blocked).

Keep the report within 12 KB: name the counting rules instead of restating them, notes at most 2 lines per row. Links in the report are site URLs (the `source:` frontmatter of the reference, plus the anchor when known); skill-relative paths break once the report sits in the repository.

Done when: every template section is filled or marked "none", the Total row matches the number of classes scanned, the report is 12 KB or less, and the developer has reviewed the report. Hold all edits until the developer reviews the report.

## 4. Site procedure (Migrate)

Walk the developer through [migrate.md](../dfflib/references/migration/migrate.md) site steps 2-6 and the report's "Developer steps". Application -> metadata (skip when `application-class` is `none`): ask the developer to confirm the class's factory field names, then hand over [application-to-metadata.apex](../dfflib/references/migration/application-to-metadata.apex) with every placeholder substituted, including the header table (rename its `placeholder` column to `value`).

Done when: the developer reports each developer step done or skipped.

## 5. Batch plan

1. Build batches: one class + its test + its metadata record each, commit-sized, ordered by the site adoption sequence (Migrate) or by the release-note changes (Upgrade).
2. Present the plan (report section 8, or the chat for Upgrade) and wait for explicit approval.

Done when: the developer approved the plan.

## 6. Execute batch by batch

Per batch:

1. Migrate: apply the "Migration from fflib" section of the layer file (`../dfflib/references/layers/*.md`). Upgrade: apply the release-note changes and the rename map. Both: apply [generation.md](../dfflib/references/generation.md).
2. Stop at the gate: name the files changed and the tests to run. The developer compiles, runs the tests and approves; the developer commits.
3. Update the batch status in the report (Upgrade: in the chat).

Done when: every approved batch passed its gate, or the developer stopped the run.

## 7. Close

Summarise the batches done and the remaining ones. After the developer confirms the install, propose updating `dfflib-version-installed`, `adoption-path` (Upgrade from then on), `fflib-customisations` (from the customisation overview) and the layer adoption table in `dfflib.project.md`. End the report (Upgrade: the chat summary, listing its developer steps) with the template's Support section. Give the support pointer (https://deloitte-engineering.github.io/dfflib/docs/how/support/) earlier when you are blocked.

Done when: the developer confirmed the summary and the proposed `dfflib.project.md` updates are accepted or declined.
