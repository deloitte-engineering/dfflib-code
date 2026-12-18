---
source: [https://deloitte-engineering.github.io/dfflib/docs/what/dfflib/, https://deloitte-engineering.github.io/dfflib/docs/what/fflib-enterprise-design-patterns/, https://deloitte-engineering.github.io/dfflib/docs/faq/, https://deloitte-engineering.github.io/dfflib/docs/why/comparison/, https://deloitte-engineering.github.io/dfflib/docs/why/business-benefits/, https://deloitte-engineering.github.io/dfflib/docs/why/technical-benefits/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# fflib vs D'fflib

Use this file to explain the delta critically: D'fflib is the recommended target, fflib is the legacy state. Detail lives in the owner files linked per row.

Answer rule: name every area in the table; for a row with no site cost, say "site states none" and point to the framework-wide costs.

## Relationship

- D'fflib is an extension of fflib/Apex Design Patterns (`fflib-apex-common`, `fflib-apex-mocks`), not a replacement of the patterns.
- Backward compatible: D'fflib is "fully backward compatible with the original fflib (apex-common) framework", so existing fflib syntax keeps working. The Database Context "is fully backward compatible and can be gradually adopted", each selector individually. Selectors 2.0 can also be upgraded per selector.
- Distributed as unlocked packages: "D'fflib" (includes the latest `fflib-apex-common` and `fflib-apex-mocks`) and "D'fflib BYO" (Bring Your Own; only D'fflib capabilities).
- The full package keeps the original fflib classes (`fflib_Application`, `fflib_SObjectDomain`, `fflib_SObjectUnitOfWork`), so auto-complete shows fflib and D'fflib classes side by side.
- Five extension areas: Database, Trigger handler framework, Metadata-driven application, Test data builder, Utilities. They cannot be shipped independently yet (interdependencies).

## Delta per area

Cost column: the cost of adopting D'fflib in that area as the site states it, or "site states none"; the framework-wide costs below apply to every area.

| Area | fflib | D'fflib | When it matters | Cost of adopting D'fflib (site-stated) |
|---|---|---|---|---|
| Application/registration ([metadata-config](concepts/metadata-config.md)) | Hand-written `Application` class with maps of SObjectType/Type per layer | Metadata (five `Dfflib_*_Config__mdt` types) read by the packaged `dfflib` class (`dfflib.unitOfWork/selector/domain/service`); one record per class | Several developers editing one Application class (merge conflicts); one compile error breaking the dependency chain | Config can change without code, "not recommended"; one Domain record per SObjectType (Selector records: see [metadata-config](concepts/metadata-config.md)); factory member names differ in case: see [metadata-config](concepts/metadata-config.md), Factory |
| Database Context/sharing ([database-context](concepts/database-context.md)) | `enforceFLS`/`enforceCRUD` booleans; `without sharing` inner classes around `Database.query()`; custom `IDML` | `dfflib_Database.Context` (`FULL`, `SHARING_SKIP_PERMISSIONS`, `NONE`, `INHERIT`) chosen by the calling class at `newInstance`; proxies run the DML/SOQL | Methods reused under different sharing; selectors that need `without sharing`; unit-testing selectors | Selector needs a static `newInstance()` boilerplate method. No enum enforces FLS/CRUD while relaxing sharing: see [database-context](concepts/database-context.md), Decision rules |
| Selectors ([selectors](layers/selectors.md)) | `Database.query()` inside the selector, so tests execute queries; fields sorted by default | Query goes through the Query Proxy: `mockExecuteQuery`, `SelectorVerificationResults`; Cursor, aggregate mocking (`dfflib_AggregateResult`), `DISTANCE`/`TYPEOF`/`FOR`; `getRelatedFieldSet()` | Selector unit tests and CPU time per query; aggregate/Cursor queries | `m_sortSelectFields` now defaults to `false` (breaks tests comparing the full `toSOQL()` string; revert with `setSortSelectFields( true )`). `getSObjectType()`/`getSObjectFieldList()` need `override` on API 65: see [known-issues](migration/known-issues.md), API 65 |
| Unit of Work ([unit-of-work](layers/unit-of-work.md)) | `fflib_SObjectUnitOfWork`, custom `IDoWork`/`IDML` for other operations | `dfflib_ISObjectUnitOfWork`: most `Database` DML, DMLOptions, SaveResults (optional), Priority, Immediate, Approvals, Emails, Events; `registerUpsert` for multiple fields; relationships per DML operation; `hasWork()`; reusable after `commitWork()` | Non-trivial DML (options, partial success, events); UoW test speed | `on...` Unit of Work hooks are removed, so project code overriding them needs alignment. Site speed claim: ">14x faster operations", benchmarked across three projects, 30 runs (five before vs five after per project), "a minimum improvement of >14x"; unit test runtimes and isolated UoW initiations; site's own figures |
| Mocking ([testing-mocking](layers/testing-mocking.md)) | Per layer: `mocks.mock(...)`, stub `sObjectType()` between `startStubbing`/`stopStubbing`, then `setMock` | `dfflib.<layer>.defineMock( mocks, ... )`: one line per mock, identical for all layers | Every test that mocks layers; a forgotten `sObjectType()` stub gives unexpected behaviour | Still uses `fflib_ApexMocks`; the saving is boilerplate (2 lines per selector/service mock), not a new mock engine |
| Triggers ([trigger-handlers](layers/trigger-handlers.md)) | `on*` hook overrides in the Domain (`fflib_SObjectDomain`); the hooks keep working in D'fflib | `dfflib_SObjectDomain.triggerHandler( X.class )` one-liner; `registerHandler( TriggerEvent, Handler.class )` in the Domain constructor; `BaseHandler` with `initialize()`/`process()`/`finalize()`; shared UoW committed after all handlers; `FireOnce` | Logic split across many triggers/events; bulk setup vs per-record work | Handlers are registered in code only. Metadata registration and `Is_Trigger_Disabled__c` are not available (see [trigger-handlers](layers/trigger-handlers.md)) |
| Test data ([testing-mocking](layers/testing-mocking.md)) | No equivalent stated on the site | Test Data Builder Framework: `TestFactory`, `DOM_*Test.Builder`, `.mock()`, `.mockWithIds()`, `.save()` | Formula/read-only fields without DML; avoiding `@TestSetup` | Builders are project-specific (one per SObject, in the domain test class) and must be written |
| Utilities ([accelerators](concepts/accelerators.md)) | `fflib_SObjects`, `fflib_SObjectDescribe` | `dfflib_Utils` (exceptions, `verifyNot*`, `message`); collection and picklist utilities, also backported to `fflib-apex-common` (PR #536) | Input validation and collection code repeated across Domains | Site states none. Usage limit: protected `fflib_SObjects` methods are only reachable inside a Domain business method |
| Entrypoints as a formal layer ([entrypoints](layers/entrypoints.md)) | Four main layers since 2014: Domain, Selector, Service, Unit of Work; Andrew Fawcett's books call the entry concept the 'Implementation Layer' | Fifth layer, Entry: platform-invoked classes (controllers, invocables, Batch, Queueable, Schedulable, REST) own validation, the transaction and response translation | Deciding where transaction and error handling live | Site states none: naming and structure only, Entrypoints inherit no framework class |

## Framework-wide costs and figures (site)

- Costs of a framework such as (D')fflib (Other alternatives page): more code and boilerplate, a steeper initial learning curve, less flexibility for small projects, and CPU time and memory overhead from the abstraction layers ("often negligible" on Salesforce). Risk of over-engineering: adopting the framework but ignoring its patterns gives the overhead without the benefits.
- Figures (business benefits page): a proper fflib implementation cuts full unit test runtime by 40-50%; D'fflib adds a further 10-20% (50-70% in total; the technical benefits page says "up to 60%"); each database interaction is ~14x faster than with fflib.

## When plain fflib is fine

The site does not argue that plain fflib is sufficient; it states these points:

- fflib adoption is phased: not all code has to follow the layers (EDP page).
- A project with no code needs neither framework (FAQ).
- Customised fflib does not force BYO: install the full package and override fflib classes via normal deployment, re-deploying the overrides after each package update when deploying deltas only (FAQ). Overriding is "not recommended unless necessary".
- Unlocked packages count towards the org's character limits (FAQ); the site offers a Managed Package discussion if that is a concern.
- Not shipped modular: a team wanting only one feature cannot install only that feature (FAQ).

## Writing plain fflib

When a team declines D'fflib, write correct fflib code anyway: use `Application`-class registration, `fflib_*` base classes and `fflib_ApexMocks`. The layer files are D'fflib-first: fflib differences appear as inline `fflib:` notes and in each layer file's "Migration from fflib" section (`layers/*.md`); use those as the reference for the plain-fflib form. State the missing D'fflib benefits as costs, not as errors.

## FAQ highlights

- Unlocked package: install and upgrade via link; unit tests run only on install/upgrade and "all tests"; source can be retrieved for learning; overriding classes is possible but complicates upgrades.
- Modular packages are a roadmap item, not available: use the full package or BYO.
- Overridden fflib classes: re-deploy them after each D'fflib package update.
- Licence: BSD-3-Clause, same as fflib; no warranty, no SLA; no dependency on Deloitte.
- AI relevancy: a consistently structured D'fflib codebase gives AI tools unambiguous context.
- Small or legacy codebases: D'fflib can be introduced iteratively, starting with small refactorings (see [adoption](adoption.md)).

## Site

- https://deloitte-engineering.github.io/dfflib/docs/what/dfflib/
- https://deloitte-engineering.github.io/dfflib/docs/what/fflib-enterprise-design-patterns/
- https://deloitte-engineering.github.io/dfflib/docs/faq/
- https://deloitte-engineering.github.io/dfflib/docs/why/comparison/
- https://deloitte-engineering.github.io/dfflib/docs/why/business-benefits/
