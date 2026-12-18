---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/trigger-handlers/, https://deloitte-engineering.github.io/dfflib/docs/what/trigger-framework/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Trigger Handlers

## Responsibilities

A Trigger Handler is a lean class for one process on one record-triggered event of one SObject. Steps: (1) screen eligible records, (2) run the process/validation or delegate to a layer, (3) optionally communicate the outcome (register on the Unit of Work, `addError`).

| Interaction | Layers |
| --- | --- |
| Called by | `dfflib_SObjectDomain` (trigger framework) |
| Calls | Domain (same SObject), Selectors, Services, Unit of Work (only for a deviating Context) |

## Decision rules

- Trigger: one per SObject, zero business logic; only call `dfflib_SObjectDomain.triggerHandler(...)`.
- Handler: one single responsibility; name the action (`ValidateDeactivation`), never `Handler1`/`AfterInsertHandler`. Bulkify; handle exceptions consciously.
- Queries (Selectors) go in `initialize()`/`finalize()`; `process()` runs per record and holds no SOQL or DML.
- Read records from `TriggerState`; `Trigger.new`/`Trigger.old` cannot be mocked.
- Register on the injected Unit of Work; leave `commitWork` to the framework (commits after all handlers).
- Deviating context for ONE handler: create a separate UoW in that handler (`dfflib.unitOfWork.newInstance(dfflib_Database.Context.NONE)`), then the handler owns exceptions and `commitWork`. For ALL handlers: set the Context in the Domain constructor. See `../concepts/database-context.md`.
- Declare a sharing mode on every handler class.
- Split data collection: collect in `initialize()` (most common) or in `process()` then query in `finalize()`. Both are valid.
- Share data within a handler through instance fields. Between handlers, changes to `TriggerState` records are visible to later handlers; other data needs a shared holder (e.g. static on the Domain, keep minimal).
- Narrow update work with `getDomain().getChangedRecords( Set<SObjectField> )` (also accepts field-name Strings).
- Choose one style per Domain, handlers or `on*` hooks; they can coexist technically, so keep to the chosen one.

## API (signatures)

```apex
dfflib_SObjectDomain.triggerHandler( Type domainClass );
registerHandler( TriggerEvent.<EVENT>, <Handler>.class );   // in Domain constructor
public class TriggerState{ public final List<SObject> currentList; public final List<SObject> originalList; }
```

| Handler member | Runs | Use |
| --- | --- | --- |
| `initialize( TriggerState ts, dfflib_ISObjectUnitOfWork uow )` | once | Data retrieval, eligibility checks |
| `Boolean process( SObject current, SObject original, dfflib_ISObjectUnitOfWork uow )` | per record | Logic, register on UoW. Return `true` if processed, `false` to skip |
| `finalize( TriggerState ts, dfflib_ISObjectUnitOfWork uow )` | once | Wrap-up, logging, extra retrieval/registration, cross-Domain calls |

All three are optional `virtual` methods of `BaseHandler`; implement with `public override`.

> Doc gap: the Trigger Framework page calls `initialize()`, `process()` and `finalize()` optional overrides; the D'fflib overview card calls them abstract methods. See https://deloitte-engineering.github.io/dfflib/docs/what/trigger-framework/ vs https://deloitte-engineering.github.io/dfflib/docs/what/dfflib/.

| `TriggerEvent` | Interface |
| --- | --- |
| `BEFORE_INSERT` / `BEFORE_UPDATE` / `BEFORE_DELETE` | `BeforeInsert` / `BeforeUpdate` / `BeforeDelete` |
| `AFTER_INSERT` / `AFTER_UPDATE` / `AFTER_DELETE` / `AFTER_UNDELETE` | `AfterInsert` / `AfterUpdate` / `AfterDelete` / `AfterUndelete` |
| `ALL` | `AllEvents` |

Execution order per event: all `initialize()` -> all `process()` (per handler, per record) -> all `finalize()` -> commit UoW. Handlers run in registration order.

## Pattern

```apex
trigger RoomTrigger on Room__c ( before insert, before update, before delete, after insert, after update, after delete, after undelete ) {
    dfflib_SObjectDomain.triggerHandler( DOM_Rooms.class );
}
```

```apex
public DOM_RoomReservations( List<RoomReservation__c> sObjectList ){
    super( sObjectList, dfflib.unitOfWork.newInstance( dfflib_Database.Context.FULL ) );
    registerHandler( TriggerEvent.BEFORE_INSERT, CalculateTotalPrice.class );
    registerHandler( TriggerEvent.BEFORE_UPDATE, CalculateTotalPrice.class );
}
```

One handler can be registered for several events. The site nests the handler class in `DOM_RoomReservations.cls` (hence `DOM_RoomReservations.CalculateTotalPrice.class` in tests). The Domain also needs its `Constructor implements dfflib_SObjectDomain.IConstructable` (see `domains.md`).

```apex
public inherited sharing class CalculateTotalPrice extends BaseHandler implements BeforeInsert, BeforeUpdate, FireOnce{
    public override void initialize( TriggerState state, dfflib_ISObjectUnitOfWork uow ){ /* bulk query via Selector */ }
    public override Boolean process( SObject current, SObject previous, dfflib_ISObjectUnitOfWork uow ){
        return true;
    }
}
```

TriggerState: the Domain constructor `super( sObjectList, uow )` enables Trigger State, so the before-phase Domain instance is reused in the after phase (fields survive, `records` refreshed). `super( sObjectList )` leaves it disabled. A nested trigger (DML inside a handler) gets a fresh Domain instance; the outer one is restored afterwards. Handler instances are created per event execution; handler fields live only within that event.

FireOnce (implement it when a record must be handled once per transaction): tracked per record, per handler-event combination, within one transaction. Records for which `process()` returned `true` are skipped on later invocations in that transaction (other trigger, Flow, own DML). When all records were processed, the whole handler is skipped, including `initialize()` and `finalize()`. Return `false` from `process()` (or omit `FireOnce`) when a later re-evaluation may be needed.

Record errors: `record.addError( 'msg' )` fails the all-or-none DML; use custom labels for user-visible text. The `dfflib_SObjectDomain.Errors` registry is `@deprecated`; use `addError` and assert with `getErrors()`.

## Testing

Use `runHandler()` to run one handler for one event with no Domain trigger execution and no DML. Mock the UoW and Selectors (`defineMock`, see `testing-mocking.md`; Selector verification in `selectors.md`).

```apex
new DOM_RoomReservations( new List<RoomReservation__c>{ res } ).runHandler(
    DOM_RoomReservations.CalculateTotalPrice.class,
    dfflib_SObjectDomain.TriggerEvent.BEFORE_INSERT,
    null,        // Map<Id, ...> oldMap, for update events
    uowMock
);
```

- Third argument: `oldMap` (`Map<Id, SObject>`) for update events, `null` for insert events.
- Keep one real DML test per trigger (e.g. a `TriggersTest` class that inserts each SObject with a trigger); otherwise the trigger has 0% coverage. Details in `testing-mocking.md`.
- Assert record errors with `getErrors()`.
- fflib: `fflib_SObjectDomain.Test.Database.onInsert/onUpdate/onDelete/onUndelete` (MockDatabase) plus `fflib_SObjectDomain.triggerHandler(...)` replays before+after phase for the whole Domain (hooks, dispatchers, handlers). Use it for hook-based Domains and `getChangedRecords()`; use `runHandler()` for handler logic. MockDatabase pitfalls: seed Ids for update/delete, earlier-call state persists (one scenario per test), real DML in the same test skips the real trigger path, Domain dependencies still need mocks.

## Pitfalls

- Overriding an `on*` hook without calling `super` bypasses the handlers registered for that event (the default hook calls `execute()`).
- A handler with its own UoW (deviating context) must commit and handle exceptions itself.
- Domain constructed with `super( sObjectList )` has no Trigger State and no handler framework.
- fflib: after-phase CRUD check throws `DomainException`; `Configuration.disableTriggerCRUDSecurity()` disables it per SObjectType.

- Domain constructor Context: pass an explicit Context.

> Doc gap: the Trigger Framework page shows the Domain constructor as `super( records, dfflib.unitOfWork.newInstance() )` without a Context; the Domains page passes `dfflib_Database.Context.FULL`. See https://deloitte-engineering.github.io/dfflib/docs/what/trigger-framework/ vs https://deloitte-engineering.github.io/dfflib/docs/how/domains/. This file uses the Domains page form.

## Not yet available

- Metadata-based handler registration (registration is only via `registerHandler` in the Domain constructor).
- `Is_Trigger_Disabled__c` (and metadata-driven partial/temporary handler disablement).

## Migration from fflib

1. Trigger: change `fflib_SObjectDomain.triggerHandler(...)` to `dfflib_SObjectDomain.triggerHandler( DOM_Rooms.class )`. Backward compatible; hooks keep working.
2. Domain: extend `dfflib_SObjectDomain` (see `domains.md`), then change `super( sObjectList )` to `super( sObjectList, dfflib.unitOfWork.newInstance( dfflib_Database.Context.FULL ) )`. This enables the handler framework and Trigger State (fflib: `Configuration.enableTriggerState()`).
3. Per hook, gradually: pick one `on*` hook or dispatcher override (start with a large or hard-to-test one) -> create a single-responsibility handler `extends BaseHandler implements <Event>[, FireOnce]` -> move logic (record loop -> `process()`, queries -> `initialize()`, DML -> register on injected UoW; optionally `getDomain().getChangedRecords()`) -> add `registerHandler( TriggerEvent.<EVENT>, <Handler>.class )` to the constructor and delete the hook override.
4. Tests: replace the MockDatabase test of the migrated hook with a `runHandler()` test; keep one real-DML test for the trigger.

## Site

- https://deloitte-engineering.github.io/dfflib/docs/how/trigger-handlers/
- https://deloitte-engineering.github.io/dfflib/docs/what/trigger-framework/
