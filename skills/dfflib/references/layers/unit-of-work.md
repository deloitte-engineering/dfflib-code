---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/unit-of-work/, https://deloitte-engineering.github.io/dfflib/docs/what/unit-of-work/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Unit of Work

`dfflib_ISObjectUnitOfWork` (impl `dfflib_SObjectUnitOfWork`), created via `dfflib.unitOfWork`. Collects registrations; `commitWork()` performs bulkified DML in one transaction (savepoint, rollback on failure).

## Responsibilities

- Separate DML from business logic; one DML per SObject + action; savepoint/rollback; relationship resolution "just in time".
- Called by (create + commit): Entrypoints (Batch, Queueable, Schedulable, controllers, invocables, REST), the Domain constructor for trigger handlers, incoming-integration Services, Trigger Handlers with a deviating Context.
- Used by (register only): Domains, Trigger Handlers, Services. The UoW never calls other layers.

## Decision rules

- Pass an explicit `dfflib_Database.Context` at `newInstance`; values and the no-Context default: [../concepts/database-context.md](../concepts/database-context.md).
- Create and commit only in the callers listed under Responsibilities; every other layer receives the UoW as a parameter.
- Use one UoW per transaction; create more only when truly needed.
- Register inside the loop, `commitWork()` once after it (registering after the loop adds a loop in the UoW).
- Pass `List<SObjectType>` only to override the metadata sequence or add unregistered types; then ONLY those types are allowed (other types throw).
- SObject DML order comes from `Dfflib_UOW_Config__mdt.SortOrder__c` (parents lower; reversed for delete). Details: `../concepts/metadata-config.md`.
- Use `registerDirty( record, dirtyFields )` to update only listed fields; else `registerDirty( record )`.
- Use `registerPriority*` to run before all standard DML (e.g. cancel old record before inserting new).
- Use `register*Immediate` for external/big objects (`Database.insertImmediate` etc.).
- Set `register*AllOrNone( type, false )` for partial success; read results via `get*Results`.
- Use `registerUpsert( record, externalIdField )` for a real upsert; `registerUpsert( record )` only dispatches to new (no Id) or dirty (Id set).

## API (signatures)

Constructors / factory (`dfflib.unitOfWork.newInstance(...)`):

| Call | Notes |
|---|---|
| `newInstance()` | metadata sequence, `INHERIT` (see the API 67 doc gap in [database-context.md](../concepts/database-context.md)) |
| `newInstance( dfflib_Database.Context )` | metadata sequence |
| `newInstance( List<SObjectType> )` | explicit sequence, `INHERIT` |
| `newInstance( List<SObjectType>, dfflib_Database.Context )` | explicit both |
| `newInstance( List<SObjectType>, IDML )`, `newInstance( IDML )` | legacy fflib `IDML`, see Migration |

`setContext( dfflib_Database.Context )`: override after construction; applied at `commitWork()` so covers work registered before and after. Prefer setting at construction.

Register family (each takes `SObject` or `List<SObject>` unless noted):

| Family | Methods | Notes |
|---|---|---|
| New | `registerNew`, `registerPriorityNew`, `registerNewImmediate` | `registerNew`/`registerPriorityNew` (single) also `( rec, SObjectField parentField, SObject parent )` |
| Dirty | `registerDirty`, `registerPriorityDirty`, `registerDirtyImmediate` | `registerDirty` also `( rec or List, List<SObjectField> dirtyFields )` and `( SObject, dirtyFields, parentField, parent )`; single also `( rec, parentField, parent )` (also priority) |
| Upsert | `registerUpsert( rec )`, `registerUpsert( rec/List, SObjectField externalIdField )`, `registerUpsert( SObject, extIdField, parentField, parent )`, `registerPriorityUpsert( rec/List, extIdField )` | field = external Id field or `Id` on same type; several external Id fields per type allowed (fflib: one) |
| Delete | `registerDeleted`, `registerPriorityDeleted`, `registerDeletedImmediate`, `registerEmptyRecycleBin`, `registerPermanentlyDeleted` | no relationship overloads |
| Undelete | `registerUndeleted` | fflib: n.a. |
| Events | `registerPublishBeforeTransaction`, `registerPublishAfterSuccessTransaction`, `registerPublishAfterFailureTransaction` | standard + custom platform events; non-event throws |
| Work | `registerWork( dfflib_SObjectUnitOfWork.IDoWork )` | runs last; Context does not apply |
| Email | `registerEmail( Messaging.Email )`, `registerEmail( Messaging.SingleEmailMessage, SObject relatedTo )` | sent after all DML; sets `WhatId` |
| Approval | `registerApprovalProcess( Approval.ProcessRequest )`, `( process, SObject relatedTo )` | sets `ObjectId` (submit) / `WorkitemId`; after all DML |

Relationships (inline overloads above, or):
- `registerRelationship( SObject, SObjectField relatedToField, SObject relatedTo [, DMLActions specificDMLAction] )`
- `registerRelationship( SObject, SObjectField relatedToField, SObjectField externalIdField, Object externalId [, DMLActions] )`
- `registerRelationship( Messaging.SingleEmailMessage, SObject )` = `registerEmail( email, relatedTo )`
- `registerRelationship( Approval.ProcessRequest, SObject )` = `registerApprovalProcess( process, relatedTo )`

DML options / AllOrNone (per SObjectType; apply to non-immediate DML; reset after commit):
`registerNewDmlOptions`, `registerDirtyDmlOptions( SObjectType, Database.DMLOptions )`; `registerNewAllOrNone`, `registerDirtyAllOrNone`, `registerDeletedAllOrNone`, `registerUndeletedAllOrNone`, `registerUpsertedAllOrNone( SObjectType, Boolean )`.

Control: `hasWork()`, `commitWork()`, `setSaveResultsRequired( Boolean )`, `resetWork()`, `resetSaveResults()`.

SaveResults (null when no DML ran for the type or SaveResults disabled): `getNewResults`, `getDirtyResults` (`List<Database.SaveResult>`); `getUpsertResults` (`List<Database.UpsertResult>`); `getDeletedResults` (`List<Database.DeleteResult>`); `getUndeletedResults` (`List<Database.UndeleteResult>`); `getEmptyRecycleBinResults` (`List<Database.EmptyRecycleBinResult>`); `getPublishResults` (`List<Database.SaveResult>`); all take `SObjectType`. `getEmailResults()` (`List<Messaging.SendEmailResult>`), `getApprovalProcessResults()` (`List<Approval.ProcessResult>`).

`DMLActions` enum ('d' prefix: NEW is reserved): `dNEW`, `dNEW_PRIO`, `dNEW_IMMEDIATE`, `dUPDATE`, `dUPDATE_PRIO`, `dUPDATE_IMMEDIATE`, `dUPSERT`, `dUPSERT_PRIO`, `dDELETE`, `dDELETE_PRIO`, `dDELETE_IMMEDIATE`, `dUNDELETE`, `dEMPTY_RECBIN`, `dPUB_BEFORE`, `dPUB_AFTER_SUCCESS`, `dPUB_AFTER_FAILURE` (v1.0.0 source).

commitWork() order: return if no work; reset previous SaveResults; savepoint; publish "before" events; priority insert/update/upsert/delete(reverse); immediate insert; insert; immediate update; upsert; update; immediate delete(reverse); delete(reverse); undelete; empty recycle bin(reverse); emails + approvals; `IDoWork`; validate all relationships resolved (else exception). On failure rollback + rethrow; finally publish after-success/failure events and reset work. fflib sends emails after `IDoWork`; D'fflib before.

## Pattern

```apex
dfflib_ISObjectUnitOfWork uow = dfflib.unitOfWork.newInstance( dfflib_Database.Context.FULL );
for( Integer i = 0, j = bookings.size(); i < j; i++ ){
    // parent may be new (no Id yet) or existing: registration is identical
    uow.registerNew( reservation, RoomReservation__c.Contact__c, c );
}
uow.commitWork();
```

Partial success:
```apex
uow.registerNewAllOrNone( RoomReservation__c.SObjectType, false ); // auto-enables SaveResults
uow.registerNew( reservations );
uow.commitWork();
List<Database.SaveResult> saveResults = uow.getNewResults( RoomReservation__c.SObjectType );
for( Integer i = 0, j = saveResults?.size() ?? 0; i < j; i++ ){ if( !saveResults[ i ].isSuccess() ){ ... } }
```

Rules per feature:
- Relationships: resolved once, at the first DML action processing the record (upserts included); bind to one action with a `DMLActions` value. Unresolved relationship (child never registered) throws at end of `commitWork()`. `registerDirty` with relationship accepts a record without Id when it is registered new in the same UoW.
- Same record new + dirty: call `registerNew` before `registerDirty`.
- Registered records are tracked by reference: later local changes are committed without re-registering. `dirtyFields` registers a clean copy instead; repeated calls merge field lists; later changes to the input are ignored; `registerDirty( record )` without fields after a `dirtyFields` registration throws.
- SaveResults: off by default. `allOrNone = false` via any `register*AllOrNone` enables them automatically; via `register*DmlOptions` call `setSaveResultsRequired( true )`. Enablement is for all SObjectTypes. Kept after commit; reset at the next `commitWork()` or `resetSaveResults()`.
- `resetWork()` runs automatically in `finally` of `commitWork()` (success and failure), so the instance is reusable. Resets: records, events, emails, approvals, relationships, DML options/AllOrNone, `IDoWork`. Kept: Context, constructor SObjectTypes, SaveResults.
- Call `resetWork()` explicitly when reusing the UoW in a `finally` after an exception before `commitWork()`; the old registrations remain otherwise.
- Events: set *Publish Immediately* on the platform event so it is not rolled back after a failure.
- Immediate ops: not rolled back on rollback, ignore DML options/AllOrNone, no relationships.
- `IDoWork`: exception rolls back all registered DML; bulk into one work object, register once, add inside the loop.

## Testing

Mock with `dfflib.unitOfWork.defineMock( mocks )` (generic mock rules: `testing-mocking.md`).
```apex
dfflib_ISObjectUnitOfWork uowMock = dfflib.unitOfWork.defineMock( mocks );
( ( dfflib_ISObjectUnitOfWork ) mocks.verify( uowMock, 1 ) ).registerNew( reservations );
( ( dfflib_ISObjectUnitOfWork ) mocks.verify( uowMock, 1 ) ).commitWork();
```
- Matcher rules, failure (`doThrowWhen`) and partial-success stubs: [testing-mocking.md](testing-mocking.md), Stubbing and verifying.

## Pitfalls

- Relying on default `INHERIT` Context hides the sharing/FLS model; pass it.
- Commit placed outside an Entrypoint breaks the transaction boundary.
- Registering a non-event in `registerPublish*` throws; registering a type outside an explicit SObject list throws.
- Wrong `SortOrder__c` (child lower than parent) fails inserts/deletes.
- `get*Results` null-checks required (`saveResults?.size() ?? 0`).
- Options/AllOrNone are cleared after commit: register again when reusing the UoW.

## Not yet available

- SaveResults per SObjectType (enabling is global; on the backlog).

## Migration from fflib

1. Create `Dfflib_UOW_Config__mdt` records for the SObject list formerly in the Application `UnitOfWorkFactory` (sequence via `SortOrder__c`). Needed for `newInstance()` calls without a `List<SObjectType>`; an explicit list needs no records.
2. Replace `[Application].unitOfWork.newInstance()` with `dfflib.unitOfWork.newInstance()`.
3. Pass a Database Context (legacy `IDML` mapping: [database-context.md](../concepts/database-context.md)); replace custom `IDML` logic with Context/SaveResults.
4. Tests: replace UoW stubs with `dfflib.unitOfWork.defineMock( mocks )`.
5. Remove overrides of the `virtual` hooks / `on*` events (removed; migrate their logic to the new mechanisms).
6. Interim only: legacy `IDML` still runs via `newInstance( List<SObjectType>, IDML )` or `newInstance( IDML )` (needs UoW config records). Do not combine with new D'fflib methods:
   - Works: `registerNew/Dirty/Deleted/PermanentlyDeleted`, `registerUpsert` (`IDML` must implement `IDMLUpsertable`), `registerPublish*`, relationships, emails, approvals (emails/approvals go via `INHERIT`).
   - Throws in `commitWork()` (rollback): priority, immediate, undelete; `registerUpsert` without `IDMLUpsertable` (`System.TypeException`).
   - Silently ignored: `register*DmlOptions`, `register*AllOrNone`; SaveResults stay null.
   - `setContext()` replaces the legacy `IDML`.

> Doc gap: the HOW page "Running a legacy IDML" Context tab shows `newInstance( new ProjectSpecificDML() )`, though the text says to migrate `IDML` to Context. See https://deloitte-engineering.github.io/dfflib/docs/how/unit-of-work/ ("Running a legacy IDML" tab vs its text).
> Doc gap: the WHAT method table lists `registerUpsert( SObject )` / `( List )` as "deprecated"; the HOW upsert section lists them as supported. See https://deloitte-engineering.github.io/dfflib/docs/what/unit-of-work/ vs https://deloitte-engineering.github.io/dfflib/docs/how/unit-of-work/.

## Site

https://deloitte-engineering.github.io/dfflib/docs/how/unit-of-work/ and https://deloitte-engineering.github.io/dfflib/docs/what/unit-of-work/
