# D'fflib migration report

Run: <Month Year> | Path: Migrate (fflib -> D'fflib) | Installed fflib version: <version | unknown> (<developer | detected>) | Target: D'fflib <x.y.z> (<developer | detected>), <release URL> | Distribution: <D'fflib | BYO | Manual>
Application class: <confirmed name(s)> | Conventions: `dfflib.project.md`
Previous run: <Month Year | none>

## 1. Customisation overview

Local `fflib_*` vs upstream fflib-apex-common <commit> / fflib-apex-mocks <commit> (per <release URL>).

| Class | Reason | Change | Still needed with D'fflib? |
| --- | --- | --- | --- |

## 2. Baseline (re-run to show progress)

| Measure | This run | Previous run |
| --- | --- | --- |
| Queries in Selectors (% of all SOQL) | | |
| Inline DML statements outside the Unit of Work | | |
| (D')fflib-structured classes vs legacy classes | | |
| Full unit test runtime (developer-measured) | | |

## 3. Per-layer findings

| Layer (site step) | Classes | Inline SOQL | Raw query in Selectors | Inline DML | `fflib_*` usages | Selectors needing `override` | `IDML` implementations | Hook-based Domains | `WithoutSharing` inner classes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 Selectors | | | | | | | | | |
| 2 Domain statics | | | | | | | | | |
| 3 Unit of Work | | | | | | | | | |
| 4 Test Factory | | | | | | | | | |
| 5 Triggers | | | | | | | | | |
| 6 Entrypoints | | | | | | | | | |
| 7 Logic to Domains/Services | | | | | | | | | |
| Unclassified | | | | | | | | | |
| Total | | | | | | | | | |

Cells are `main / test`; `0` = none found, `n/a` = column does not apply, `-` = no class. Counting rules: the D'fflib skill set's migration assessment rules.

Interfaces: <name (row), ... | none>
Unclassified classes: <names | none>

## 4. Effort and impact

Effort by classes in the layer: S = 5 or fewer, M = 6-20, L = more than 20.

| Layer | Classes | Effort (S/M/L) | Impact | Notes |
| --- | --- | --- | --- | --- |

## 5. Recommendation: gradual or big-bang

<Recommendation and reason, following the site adoption sequence and the team familiarity in the conventions.>

## 6. Risks

| Risk | Applies? | Mitigation |
| --- | --- | --- |
| API 65: selector `override` | | https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#known-migration-issues, API 65 |
| API 67: default user mode and `with sharing` | | https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#known-migration-issues, API 67 |
| <other> | | |

## 7. Doc gaps met

| Gap | Sources | Handling agreed |
| --- | --- | --- |

## 8. Batch plan (approved before any edit)

One batch = one class + its test + its metadata record. Each batch ends at a gate the developer runs: compile and run the tests named.

| Batch | Layer step | Class | Test | Metadata | Gate (tests to run) | Status |
| --- | --- | --- | --- | --- | --- | --- |

## Developer steps

Human-only. Steps and wording: https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#migrate-from-fflib. Fill each line with the project's values.

- [ ] Site step 2, baseline: all classes compile, all tests pass, result recorded (<test run command or org>)
- [ ] Site step 3, install: package <version> in a sandbox, shown in Setup -> Installed Packages; known issues applied
- [ ] Site step 4, overrides: <class list from section 1> deployed over the package classes | none: no customisations, step skipped
- [ ] Site step 5, post-install validation: compile and tests match or beat the baseline
- [ ] Site step 6, remove `fflib_*` and <Application class> from the repository (full package only)
- [ ] Application -> metadata dry run (`dryRun = true`): <Application class>, fields <UoW/Selector/Domain/Service field names>; debug log reviewed
- [ ] Application -> metadata real run (`dryRun = false`): <config records to verify per layer>; deployment succeeded

## Appendix A. Findings per file

Top 10 files by total count, with counts per column; line numbers only for files with 10 or fewer items.

| File | Row | Counts | Lines |
| --- | --- | --- | --- |

## Support

GitHub Issues and Discussions, maturity assessment and trainings: https://deloitte-engineering.github.io/dfflib/docs/how/support/
