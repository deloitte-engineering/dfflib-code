---
name: dfflib-review
description: "Reviews Apex against D'fflib layer rules and API usage, with Must/Should/Could findings. Use when reviewing a diff, branch or files in a fflib or D'fflib codebase."
license: CC-BY-NC-4.0 AND BSD-3-Clause (see dfflib/NOTICE)
compatibility: requires the dfflib skill installed alongside
---

# D'fflib review

Requires `dfflib` installed alongside (references: `../dfflib/references/`).

## 1. Scope and conventions

1. Input: a diff, a branch (diff against its base) or a file list. Review the changed lines and the code they call; review untouched code only where a changed line depends on it. **Full review** (a file list or folder without a diff): all code in scope is existing code and is reviewed in full; qualifiers such as "new" in the rows are dropped.
2. Read `dfflib.project.md`. When it is missing, ask the developer: run `dfflib-setup` first, or review now with every legacy construct rated Could (migration opportunity). Say in the output that conventions were missing.
3. Read the reference for each layer touched (`../dfflib/references/layers/*.md`) before rating it.

Done when: the file list is fixed and the layer adoption status per layer is known (or treated as not adopted).

## 2. Severity

| Severity | Meaning |
| --- | --- |
| Must | Fix before merge |
| Should | Fix in this change unless the developer agrees otherwise |
| Could | Optional improvement or migration opportunity |

## 3. Checklist

Apply every row to every file in scope.

In the Reference column, "layer file" is the [layers/](../dfflib/references/layers/) reference of the changed class's layer (e.g. [selectors.md](../dfflib/references/layers/selectors.md)).

| Category | Finding | Severity | Reference |
| --- | --- | --- | --- |
| Layer | Call in an n.a. cell of the invocation matrix (e.g. a Selector calling a Service, any Apex calling an Entrypoint, except Scheduled Apex starting a Batch). A Selector instantiating another Selector only to build a subselect (`new SEL_X().addQueryFactorySubselect*()`) is fine (doc gap in selectors.md) | Must | [overview.md](../dfflib/references/layers/overview.md) |
| Layer | Call in a caution cell without a stated reason (Domain -> Service/UoW, Domain -> another Domain class, Service -> Service/UoW; Domain -> Domain calls within the same Domain class are fine). Trigger Handlers calling a Service are fine; a handler creating a Unit of Work is fine only for a deviating Context | Should | [overview.md](../dfflib/references/layers/overview.md) |
| API | D'fflib code only (`dfflib.*` factories, `dfflib_*` base classes; legacy fflib calls are rated by the Legacy row): Selector or Unit of Work `newInstance` without an explicit `dfflib_Database.Context` (a Selector's no-arg overload that sets an explicit default Context is fine) | Must | [database-context.md](../dfflib/references/concepts/database-context.md) |
| API | Wrong factory or base class (e.g. `fflib_SObjectSelector` in a D'fflib Selector, PascalCase `Application.Selector` with D'fflib) | Must | layer file, [metadata-config.md](../dfflib/references/concepts/metadata-config.md) |
| API | Feature listed under "Not yet available" used as if shipped | Must | layer file |
| API | Missing `Dfflib_*_Config__mdt` record for a new Domain, Selector or Service, or for an SObjectType registered on a Unit of Work created without a `List<SObjectType>` | Must | [metadata-config.md](../dfflib/references/concepts/metadata-config.md) |
| API | Static `newInstance()` and direct factory calls mixed for the same layer | Should | layer file |
| API | D'fflib-based Domain (extends `dfflib_SObjectDomain`) only: constructor `super( sObjectList )` without a Unit of Work and Context: no handler framework, no Trigger State | Should | [trigger-handlers.md](../dfflib/references/layers/trigger-handlers.md) |
| Conventions | Prefix or test suffix differs from `dfflib.project.md`; style or test-factory deviates from `dfflib.project.md` or project instruction files. A legacy class name recorded in `dfflib.project.md` conforms | Should | `dfflib.project.md` |
| Tests | In-scope class (Domain, Selector, Service, Entrypoint, handler) has no test class | Must | [testing-mocking.md](../dfflib/references/layers/testing-mocking.md) |
| Tests | No assertions | Must | [testing-mocking.md](../dfflib/references/layers/testing-mocking.md) |
| Tests | Real DML or SOQL where mocks fit; missing `mockExecuteQuery`/`verify*` (Selector), `defineMock` for each consumed Selector, Service or Domain, `runHandler` (handler) | Should | [testing-mocking.md](../dfflib/references/layers/testing-mocking.md), layer file Testing |
| Bulkification | SOQL or DML inside a loop | Must | [guidelines.md](../dfflib/references/guidelines.md) |
| Bulkification | Single-record signature where a `Set<Id>` / `List<SObject>` fits | Should | [guidelines.md](../dfflib/references/guidelines.md) |
| Legacy | Legacy construct (table below) | Must when its layer is adopted or partial, else Could | the row's Reference below |

Legacy constructs: the detection list. The layer step's adoption status ([adoption.md](../dfflib/references/adoption.md) sequence) decides the severity; the fix is the "Migration from fflib" section of the Reference file.

| Construct | Layer step | Reference |
| --- | --- | --- |
| Inline SOQL or `Database.query` outside a Selector; `Database.query( qf.toSOQL() )` inside a Selector; `enforce` Booleans on `newQueryFactory`; `WithoutSharing` inner classes; `withSharing` Boolean parameters; `fflib_SObjectSelector` base, `Application.Selector` factory, `fflib_Application.SelectorFactory` declaration, Selector `newInstance` without a Context; no `override` on `getSObjectType()` / `getSObjectFieldList()` | 1 Selectors | [selectors.md](../dfflib/references/layers/selectors.md) |
| SObject constants or picklist values hardcoded where they are not a Domain static | 2 Domain statics | [domains.md](../dfflib/references/layers/domains.md) |
| Inline DML outside the Unit of Work; custom `IDML` implementations; `Application.UnitOfWork` factory, `fflib_Application.UnitOfWorkFactory` declaration | 3 Unit of Work | [unit-of-work.md](../dfflib/references/layers/unit-of-work.md) |
| Test data inserted where the project's test data approach provides builders | 4 Test Factory | [testing-mocking.md](../dfflib/references/layers/testing-mocking.md) |
| `on*` hook overrides for new trigger logic; `fflib_SObjectDomain` base, `Application.Domain` factory, `fflib_Application.DomainFactory` declaration, fflib-based Domain constructor `super( sObjectList )` | 5 Triggers | [trigger-handlers.md](../dfflib/references/layers/trigger-handlers.md) |
| Platform-invoked class holding business logic or a missing transaction boundary | 6 Entrypoints | [entrypoints.md](../dfflib/references/layers/entrypoints.md) |
| Business logic in Entrypoints, triggers or utilities, outside a Domain or Service; `Application.Service` factory, `fflib_Application.ServiceFactory` declaration | 7 Logic to Domains/Services | [domains.md](../dfflib/references/layers/domains.md), [services.md](../dfflib/references/layers/services.md) |
| `mocks.mock` + `sObjectType()` stub + `setMock` where `defineMock` fits | step of the mocked class's layer | [testing-mocking.md](../dfflib/references/layers/testing-mocking.md) |

Rate project conventions (style, naming, test factories) with the Conventions row. When a project convention conflicts with a framework rule, report both sides as one finding and let the developer decide.

Done when: every checklist row was applied to every file in scope.

## 4. Output

In the chat, per file:

| Severity | Line | Category | Finding | Fix | Reference |
| --- | --- | --- | --- | --- | --- |

Rules:

- One row per construct per line; a construct matching several checklist rows gets the highest severity, with the other rows named in the Finding.
- Line `-` for a whole-file finding (e.g. a missing test class).
- A file in scope without findings gets one row: `<file>: no findings`.
- Reference cells are site URLs: the `source:` frontmatter URL of the reference the checklist row names, plus the anchor when known. Skill-relative paths break in the written file. Exception: Conventions rows cite `dfflib.project.md`; rows citing "layer file" use that layer's reference URL.
- After each file's table, a subtotal line `<file>: Must n | Should n | Could n`.
- Then one totals line: `Must: n | Should: n | Could: n`, each the count of rows with that severity.

Ask the developer for a file path (default: `dfflib-review.md` at the repository root) and write the same content there as Markdown.

Done when: every finding has a line, a fix and a site URL reference; the totals equal the row counts; and the output exists in the chat and in the named file.
