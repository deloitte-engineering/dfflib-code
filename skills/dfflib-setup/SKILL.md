---
name: dfflib-setup
description: "Sets up D'fflib conventions for a Salesforce project: detects the Application class, naming, distribution and adoption maturity, then writes dfflib.project.md. Use before first D'fflib code generation or migration, when D'fflib conventions change, or when another dfflib skill needs conventions and dfflib.project.md is missing."
license: CC-BY-NC-4.0 AND BSD-3-Clause (see dfflib/NOTICE)
compatibility: requires the dfflib skill installed alongside
---

# D'fflib setup

Requires `dfflib` installed alongside (references: `../dfflib/references/`).

Output: a team-committed conventions file `dfflib.project.md` at the repository root, filled from [assets/dfflib.project.template.md](assets/dfflib.project.template.md). The other `dfflib` skills read it before generating, migrating or reviewing code.

Runs when the developer asks, and when another `dfflib` skill needs conventions and the file is missing. When the file exists, update it instead of starting over: show the current values as the hints.

## 1. Detect

Read the repository only; change nothing yet. Collect:

| Signal | How |
| --- | --- |
| AI instruction files | Presence of `AGENTS.md`, `CLAUDE.md`, `CONTEXT.md`, `.github/copilot-instructions.md`, `.github/instructions/`, `.cursor/rules`, `.agents/skills`, `.github/skills`, `.claude/skills`, `docs/adr`. Read the ones present for existing naming, test and logging conventions. |
| Application class(es) | Search Apex for `new fflib_Application.UnitOfWorkFactory` and `new dfflib_Application.UnitOfWorkFactory`, static fields typed `fflib_Application.UnitOfWorkFactory` or `dfflib_Application.UnitOfWorkFactory` (the sample code assigns a subclass), and classes extending either. Any class matching one of these signals is an Application class candidate. |
| Prefixes in use | Count Apex class names per prefix (text before the first `_`), e.g. `DOM_` 12, `SEL_` 9. |
| Test suffix | Count test class name endings (`Test`, `_Test`, `_TEST`, ...). |
| Test data factory | Classes whose name contains `TestFactory`, `TestData`, `TestUtil` or `DataFactory`, and the Test Data Builder (`TestFactory` with `dfflib_UT_SObjectFactory`). |
| Distribution | `sfdx-project.json` `packageAliases` and `dependencies` naming fflib or D'fflib; `fflib_*` and `dfflib_*` classes in source (weak hint: source copies fit Manual or BYO, but also overrides or a full-package repository not yet cleaned up). |
| Layer usage | Counts per layer: classes extending `fflib_SObjectSelector` / `dfflib_SObjectSelector`, `fflib_SObjectDomain` / `dfflib_SObjectDomain`; Unit of Work usage; `BaseHandler` handlers; inline `[SELECT` and `Database.query` outside Selectors; inline DML outside the Unit of Work. |

Done when: every signal in the table has a value or "not found".

## 2. Confirm the Application class

- One found: show its name and path; ask the developer to confirm it is the Application class.
- Several found (e.g. one per package): list them; ask which are in scope.
- None found: record `none`.

Done when: the developer confirmed the name(s) or `none`.

## 3. Ask, one question at a time

For each question show the detection hint and a recommended answer. The developer's answer decides; detection is only a hint.

1. **Adoption path**: Fresh / Migrate / Upgrade, as defined in [adoption.md](../dfflib/references/adoption.md), Adoption path. For Upgrade, ask the installed version. Fresh and Migrate record `dfflib-version-installed: none`. Recommend the path the detection implies: `fflib_*` present (package or source classes) without D'fflib -> Migrate; `dfflib_*` or a D'fflib package -> Upgrade; neither `fflib_*` nor `dfflib_*` -> Fresh.
2. **Distribution** and **fflib customisations**: D'fflib / BYO / Manual (recorded with these values). Hint: the distribution signals. Recommend:
   - D'fflib (full package): the default.
   - With fflib customisations: still the full package; deploy the customised classes as overrides (FAQ "Am I restricted to D'fflib BYO when I have customised fflib?"). Override procedure: [migrate.md](../dfflib/references/migration/migrate.md), Customisation overview.
   - BYO: only when the team explicitly wants to own the fflib version. Fresh: deploy the fflib classes first; Migrate: check the BYO prerequisites ([migrate.md](../dfflib/references/migration/migrate.md)).
   - Manual: mention it exists; recommend the full package or BYO instead.
   For customisations, record what the developer knows (class | reason | change); when none are known, ask what to record: recommend `none` for Fresh, and `unknown until the dfflib-migrate customisation overview` for Migrate and Upgrade. For Migrate, `dfflib-migrate` produces the full overview.
3. **Layer adoption progress** along the site sequence ([adoption.md](../dfflib/references/adoption.md), Layer sequence): per step not started / partial / adopted. Hint: the layer usage counts. Recommend per layer: no D'fflib usage -> not started; D'fflib and legacy constructs -> partial; D'fflib only, no legacy constructs -> adopted. Fresh projects start at not started; Migrate and Upgrade projects often mix statuses.
4. **Team familiarity**: new / familiar with (D')fflib (the first question of the refactoring decision in `adoption.md`). Hint: whether (D')fflib classes exist. Recommend `new` when none are detected; otherwise give no recommendation.
5. **Default Database Context**: `FULL` / `SHARING_SKIP_PERMISSIONS` / `NONE` / `INHERIT` ([database-context.md](../dfflib/references/concepts/database-context.md)). No detection hint. Recommend `FULL`.
6. **Prefixes and test suffix**: show the detected prefix and test suffix counts beside the site defaults ([guidelines.md](../dfflib/references/guidelines.md); `SEL_` comes from the site examples). Recommend: keep the existing prefixes and record the mapping per layer; the site defaults for layers without detected prefixes. Source column: `project` (detected), `site default` (guidelines.md) or `site example` (`SEL_`). Test suffix: recommend the detected suffix, else `Test` (guidelines.md). Existing classes keep their names; renaming is out of scope.
7. **Test data approach**: an existing factory is recorded and used by the other skills. For new projects, recommend the D'fflib Test Data Builder ([testing-mocking.md](../dfflib/references/layers/testing-mocking.md)); migrating an existing factory is optional and can come later.

Done when: all 7 answers are recorded.

## 4. Draft the changes and confirm

Show the developer, before writing anything:

1. The filled `dfflib.project.md`. Dates are "Month Year".
2. The pointer edits from [assets/agents-pointer.md](assets/agents-pointer.md): one line appended to `AGENTS.md`, and to `CLAUDE.md` and `.github/copilot-instructions.md` when they exist. When `AGENTS.md` is missing, ask whether to create it with only the pointer line; recommend yes (most agents read it).
3. `CONTEXT.md`: only when it exists in glossary format, offer the framework terms Entrypoint, Domain, Selector and Database Context as vocabulary entries (term + one-line definition from the references). Vocabulary only.

Write after the developer confirms; apply their corrections first.

Done when: the developer confirmed; `dfflib.project.md` plus the confirmed pointer and vocabulary edits are written; and every value in `dfflib.project.md` is an answer, with no `<...>` placeholder or template text left.

## 5. Hand back

Report the written files in one line each. When another `dfflib` skill started setup, return to it.

Done when: every written file is reported and control is back with the calling skill (if any).
