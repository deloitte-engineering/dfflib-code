---
source: [https://deloitte-engineering.github.io/dfflib/docs/what/database-context/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Database context

`dfflib_Database.Context` is one enum that sets sharing and FLS/CRUD together for DML (Unit of Work) and SOQL (Selectors). It is built on `WITH USER_MODE` / `System.AccessLevel` (API 57+). The Database Proxy classes run the actual `System.Database` calls.

## Values

| Value | Sharing | FLS/CRUD | AccessLevel | Typical use |
| --- | --- | --- | --- | --- |
| `FULL` | `with sharing` | enforced | `USER_MODE` | Recommended choice: apply the user's records and permissions |
| `SHARING_SKIP_PERMISSIONS` | `with sharing` | skipped | `SYSTEM_MODE` | Community user lacks SObjectType access but must stay restricted in record access |
| `NONE` | `without sharing` | skipped | `SYSTEM_MODE` | Guest user must run a specific restricted database action |
| `INHERIT` | `inherit sharing` | skipped | `SYSTEM_MODE` | Defer sharing to the caller, e.g. a Service called from a Batch job or user context |

## Decision rules

- Choose `FULL` when the running user's records and permissions must apply.
- Choose `SHARING_SKIP_PERMISSIONS` to keep record sharing but skip object/field permissions.
- Choose `NONE` to read or write all records regardless of sharing.
- Choose `INHERIT` for reusable code whose sharing is decided by its caller.
- Without a Context, Selectors and the Unit of Work use `INHERIT` (v1.0.0 source: `dfflib_SObjectSelector`, `dfflib_SObjectUnitOfWork`): explicit `SYSTEM_MODE`, sharing from the calling chain.
- No enum enforces FLS/CRUD while relaxing sharing. For that case, construct with `Context.NONE` and pass `assertCRUD` and `enforceFLS` as `true` to `newQueryFactory( assertCRUD, enforceFLS, includeSelectorFields )` (see [selectors](../layers/selectors.md)).

## How to pass

The calling class passes the Context at construction, so the same method is reusable under different sharing contexts:

```apex
dfflib_ISObjectUnitOfWork uow = dfflib.unitOfWork.newInstance( dfflib_Database.Context.INHERIT );
List<Lead> newLeads = SEL_Leads.newInstance( dfflib_Database.Context.FULL ).getPendingLeads();
```

- Selectors need a static `newInstance( dfflib_Database.Context )` boilerplate method (migration: [selectors](../layers/selectors.md)).
- Unit of Work: set the Context at construction; `setContext()` also exists (owner: [unit-of-work](../layers/unit-of-work.md)).
- fflib: no Context. Sharing came from the class keyword, the `enforce` Booleans and `IDML` implementations.
- Using a Context removes: `without sharing` inner classes in Selectors (and the extra bind-variable method signatures they needed), custom `IDML` implementations.

## Legacy mapping

| Legacy | Context |
| --- | --- |
| `DataAccess.LEGACY` | `INHERIT` |
| `DataAccess.USER_MODE` | `FULL` |
| `DataAccess.SYSTEM_MODE` | `INHERIT` |
| `fflib_SObjectUnitOfWork.SimpleDML` | `INHERIT` |
| `fflib_SObjectUnitOfWork.UserModeDML` | `FULL` |

- Existing `enforceFLS`, `FLSEnforcement` and `DataAccess` constructions keep working (backward compatible).
- A Selector `without sharing` that calls an inherited base method (e.g. `selectSObjectsById()`) now runs without sharing, where fflib's `with sharing` base applied sharing. Pass `Context.NONE` explicitly when the Selector must see all records.
- Unit of Work with a legacy `IDML`: see [unit-of-work](../layers/unit-of-work.md), Migration from fflib.

## API 67

Classes on API 67.0+ default to `with sharing` when no sharing keyword is set, and database operations default to user mode when no access mode is set. D'fflib classes run on API 68.0, so the defaults apply to them wherever no Context sets an explicit mode (see below).

- fflib selectors keep the API version of their own class; no change unless that version is raised.
- D'fflib selectors and the Unit of Work run on API 67.0+ (the query and DML are in the Database Proxy classes). Without a `Context` they use `INHERIT`, which passes `AccessLevel.SYSTEM_MODE` explicitly (`dfflib_Database.cls`), so the API 67 user-mode default does not apply; sharing comes from the calling chain.
- Mitigation: see [known-issues.md](../migration/known-issues.md), API 67.

> Doc gap: the Get started API 67 known issue says D'fflib selectors without a Context run in user mode and a Unit of Work without a Context enforces sharing, CRUD and FLS; the v1.0.0 source defaults both to `INHERIT` (`SYSTEM_MODE`), as the Unit of Work page also says. See https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#known-migration-issues vs https://deloitte-engineering.github.io/dfflib/docs/how/unit-of-work/. Always pass a Context explicitly.

## Pitfalls

- Pass a Context at `newInstance`; do not rely on defaults.
- Selector unit tests: Shield-encrypted `Name` fields cannot be sorted, so exclude them from selector tests.
- `Individual` is only available with Data Protection and Privacy enabled; unit tests use `ContactRequest` and `Solution` (failing inserts: see [metadata-config](metadata-config.md), Types, `Dfflib_Config__mdt`).

## Site

- https://deloitte-engineering.github.io/dfflib/docs/what/database-context/
