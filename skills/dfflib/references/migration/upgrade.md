---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/get-started/, https://github.com/deloitte-engineering/dfflib-code/releases]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Upgrade D'fflib to a later version

The site owns the procedure: https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#upgrade. GitHub owns the per-version changes: https://github.com/deloitte-engineering/dfflib-code/releases. Read both live; this file is the agent workflow around them.

Package installs, deploys and Setup checks are developer steps ([hub rule](../../SKILL.md), Human-only steps).

## When

- Adoption path Upgrade ([adoption.md](../adoption.md), Adoption path). Migrate -> [migrate.md](migrate.md).

## Site steps (headings only)

Site step 1 Review release notes (including the checksum at the bottom of the notes: the files changed in that release; v1.0.0 shows only a "Full Changelog" link). Site step 2 Org baseline. Site step 3 Install the unlocked package. Site step 4 Re-apply overrides (a minor change to each override forces a CI/CD delta). Site step 5 Post-install validation. Site step 6 Start leveraging.

## Workflow

1. Fetch the release notes of every version after the installed one up to the target. Collect per version: breaking changes, API version, BYO prerequisites, new features, changed files (checksum). When the fetch fails, ask the developer to paste the notes.
   Done when: every version in between is read, and the list names each one.
2. When the notes announce renames, derive the rename map live: `GET https://api.github.com/repos/deloitte-engineering/dfflib-code/git/trees/<tag>?recursive=1` for the installed and the target tag, then pair class names and custom metadata type names across both trees (pre-v1.0 -> v1.0.0: `fflib` -> `dfflib`, `fflib_` -> `dfflib_`, `FFLIB_` -> `Dfflib_` for the D'fflib-owned files only; upstream `fflib_*` classes without a `dfflib_` counterpart keep their name). Inner types (`.Context`, `.IConstructable`) follow their containing class. Confirm factory member names (e.g. `fflib.selector` -> `dfflib.selector`) by reading the target tag's `dfflib.cls`. Prefer the trees over the compare API, which returns at most 300 files (https://docs.github.com/en/rest/commits/commits#compare-two-commits).
   Done when: every renamed class and metadata type has an old -> new row.
3. Locate usages in project code for the changes the release notes name: class references, `extends`/`implements`, factory calls, test data classes, custom metadata records and type references. Scan for nothing else. List each release-note item without usages as "no usages".
   Done when: every named change has its usage list (or "no usages").
4. Cross-check API version changes against [known-issues.md](known-issues.md), and customisations against the overview in `dfflib.project.md` (site step 4: re-apply each customisation on the new class version; never redeploy the old customised file).
5. Present in the chat: per version the changes, their usages, overrides to re-apply, human-only steps. Then return to the calling skill.

## Pre-1.0 to 1.0

Pre-v1.0 -> v1.0.0 is an Upgrade. The v1.0.0 release notes announce the move from `fflib`-prefixed D'fflib classes to `dfflib_` and the metadata types to the `Dfflib_` prefix: derive the map with workflow step 2 (the installed tag and `v1.0.0`).

> Doc gap: the site's upgrade guide and known migration issues do not cover this rename, and no procedure is published for existing `FFLIB_*__mdt` records or code that keeps the pre-v1.0 names. See https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#known-migration-issues vs https://github.com/deloitte-engineering/dfflib-code/releases/tag/v1.0.0. State the gap, show the usages, let the developer decide the procedure, and suggest raising it via https://deloitte-engineering.github.io/dfflib/docs/how/support/.

> Doc gap: v1.0.0 moves D'fflib to API 68.0; the known migration issues list nothing for API 68 and say nothing about raising the project's own `sourceApiVersion`. See https://github.com/deloitte-engineering/dfflib-code/releases/tag/v1.0.0 vs https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#known-migration-issues. The developer decides.

## Site

- https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#upgrade
- https://github.com/deloitte-engineering/dfflib-code/releases
