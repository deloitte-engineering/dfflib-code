---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/selectors/, https://deloitte-engineering.github.io/dfflib/docs/what/selectors/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Selectors

## Responsibilities
- One Selector per SObject: builds the SOQL (fields, filters, order) and hands execution to the database proxy. Called by Entrypoints, Domains, Services, Trigger Handlers; calls no other layer, except instantiating another Selector to build a subselect (Decision rules).
- Return `List<SObject>` (or `SObject`, throwing when 0 or >1 rows); convert to wrapper classes in the caller.
- Make methods bulkified (`Set<Id>` / `List<SObject>` input), caller-agnostic, named for purpose (`selectByRoomId`).
- SOSL spanning several SObjects belongs in a SOSL Service; SOSL fixed to one SObjectType may live in that Selector.

## Decision rules
- Pass the Context at `newInstance(ctx)`; the caller decides security/sharing. Values: `../concepts/database-context.md`.
- Registration in `Dfflib_Selector_Config__mdt`: `../concepts/metadata-config.md`.
- Start with `newQueryFactory()`; use `newQueryFactory( false )` for aggregate queries and access-restricted users.
- Finish with the `this.` execute method matching the return type (table below).
- Subselect: `qf.subselectQuery( rel )` (blank, SObject needs no Selector) or `new SEL_X().addQueryFactorySubselect( qf, rel )` (Selector fields/ORDER BY/security).
- Add parent fields via `getRelatedFieldSet()` + `newQueryFactory( true, true )`, not a subselect.
- Use `SObjectField` tokens over Strings; use Strings for parent fields and aliased aggregates.
- Bind variables (`:name`) in the conditions; pass values via the bind Map. Join multiple conditions with `String.join( list, ' AND ' )`.
- Mock through the Apex Stub API; no `ISelector` interface needed.
- Call `dfflib.selector.newInstance( SObjectType, ctx )` directly only if you accept the cast; factory style: [services.md](services.md), Pattern.

## API (signatures)
Base class `dfflib_SObjectSelector`.

```apex
public with sharing class SEL_RoomReservations extends dfflib_SObjectSelector{
    public static SEL_RoomReservations newInstance( dfflib_Database.Context ctx ){
        return ( SEL_RoomReservations ) dfflib.selector.newInstance( RoomReservation__c.SObjectType, ctx );
    }
    public override Schema.SObjectType getSObjectType(){ return RoomReservation__c.SObjectType; }
    public override List<Schema.SObjectField> getSObjectFieldList(){
        return new List<Schema.SObjectField>{ RoomReservation__c.Id, RoomReservation__c.Room__c };
    }
    // optional
    public override Set<String> getRelatedFieldSet(){ return new Set<String>{ 'Room__r.Name' }; }
}
```
- `override` is required on `getSObjectType()` and `getSObjectFieldList()`: [../migration/known-issues.md](../migration/known-issues.md), API 65.
- `newQueryFactory()` -> selector fields yes, related no. `newQueryFactory( false )` -> neither. `newQueryFactory( true, true )` -> both. Legacy `newQueryFactory( includeSelectorFields )` and `newQueryFactory( assertCRUD, enforceFLS, includeSelectorFields[, includeRelated] )` still work; use in existing code only. The `dataAccess` overload is `private` in v1.0.0: use `setDataAccess( DataAccess )` (doc gap: the site's method table lists it as public; https://deloitte-engineering.github.io/dfflib/docs/how/selectors/ vs `dfflib_SObjectSelector.cls`).

| Execute | Returns |
|---|---|
| `this.executeQuery( qf, bindVars )` | `List<SObject>` |
| `this.executeAggregateQuery( qf, bindVars )` | `List<dfflib_AggregateResult>` |
| `this.getQueryLocator( qf, bindVars )` | `Database.QueryLocator` (Batch) |
| `this.getCursor( qf, bindVars )` | `Database.Cursor` |
| `this.getPaginationCursor( qf, bindVars )` | `Database.PaginationCursor` |

All accept a `dfflib_QueryFactory` or raw SOQL String; `bindVars` (`Map<String, Object>`) is optional. Inherited base methods: `selectSObjectsById( Set<Id> )`, `queryLocatorById( Set<Id> )`, `selectDeleteBatchRecords( String condition )`, `selectAllSObjectRecords()`.

`dfflib_QueryFactory` methods:
- Fields: `selectField(s)` (`SObjectField` or `String`; plural takes List or Set, prefer Set), `selectFieldSet( FieldSet )`, `selectFieldsTypeOf( 'Who', Map<SObjectType, Set<SObjectField>> )` (not with GROUP BY).
- Filter: `setCondition( String )`, `setLimit( n )`, `setOffset( n )` (max 2,000; needs strict ORDER BY), `setAllRows( true )`.
- Order: default is `Name`, else `CreatedDate`, else `Id`. `addOrdering` appends, `setOrdering` replaces, `emptyOrdering()` clears; args `( SObjectField | String, dfflib_QueryFactory.SortOrder [, nullsLast] )`.
- Aggregate: `setGroupByField( field )` (clears ORDER BY unless `preserveOrderings` true), `setHaving( String )`.
- Clauses: `setForView/setForReference/setForUpdate( true )`.
- Location: `getDistanceString( SObjectField, dfflib_QueryFactory.DistanceUnit.KILOMETERS | MILES )`.
- Subselect: `addQueryFactorySubselect( qf, rel [, includeSelectorFields] )`, `addQueryFactorySubselectNoAccessChecks( qf, rel, includeSelectorFields )`.

## Pattern
```apex
public List<RoomReservation__c> selectByRoomIds( Set<Id> roomIds ){
    dfflib_QueryFactory qf = newQueryFactory();
    qf.setCondition( 'Room__c IN :roomIds' );
    return this.executeQuery( qf, new Map<String, Object>{ 'roomIds' => roomIds } );
}
// caller: SEL_RoomReservations.newInstance( dfflib_Database.Context.FULL ).selectByRoomIds( roomIds );
```
Aggregate: `newQueryFactory( false )`, `selectField( 'COUNT( Id ) numOpen' )`, `setGroupByField( RoomReservation__c.Room__c )`, return `this.executeAggregateQuery( qf, binds )`; read with `result.get( 'numOpen' )` (alias String, cast the value).

Cursor: same method, end with `return this.getCursor( qf, bindVars );`.

## Testing
Selector tests assert query construction and bind values; skip data creation and `Limits.getQueryRows()`.

| Step | Method |
|---|---|
| Mock proxy | `mockExecuteQuery()`; `mockExecuteAggregateQuery()` (also stubs empty `List<AggregateResult>`). Both return `fflib_ApexMocks` |
| Verify, no binds | `verifyQuery( mocks )`, `verifyQueryLocator( mocks )`, `verifyCursor( mocks )`, `verifyPaginationCursor( mocks )` |
| Verify, with binds | same names + `AndBindVariableKeys( mocks )`; asserts every `:bindVar` has a Map key |

Each verify returns `SelectorVerificationResults` (fields `dfflib_QueryFactory qf`, `String query`, `Map<String, Object> map_bindVariables`):
- `validateTable( SObjectType )`
- `validateFields( Set<SObjectField> | Set<String> )` - all listed fields are in the `SELECT` (others may be too); lowercases input; use `Set<String>` for aggregate expressions
- `validateCondition( String )` exact, case-insensitive; `validateCondition( String, true )` partial
- `validateBindVariableValue( key, value )`

```apex
SEL_RoomReservations selector = SEL_RoomReservations.newInstance( dfflib_Database.Context.FULL );
fflib_ApexMocks mocks = selector.mockExecuteQuery();
selector.selectByRoomIds( roomIds );
selector.verifyQueryAndBindVariableKeys( mocks )
    .validateCondition( 'Room__c IN :roomIds' )
    .validateBindVariableValue( 'roomIds', roomIds )
    .validateFields( new Set<SObjectField>{ RoomReservation__c.Room__c } );
```
- QueryFactory lowercases fields to deduplicate; compare manual asserts against lowercase. Legacy `enforceFLS` keeps input casing.
- Select fields are unsorted by default (`m_sortSelectFields` false; `setSortSelectFields( true )` restores sorting); full `toSOQL()` string comparisons must not assume order.
- Mock a Selector in caller tests: `dfflib.selector.defineMock( mocks, SEL_X.class, X__c.SObjectType )` (see `testing-mocking.md`).
- Several `dfflib_AggregateResult` rows with different `get()` returns: [testing-mocking.md](testing-mocking.md), Stubbing and verifying.

## Pitfalls
- `GROUP BY`: exclude default fields (`newQueryFactory( false )`); every selected field must be grouped or aggregated. Unaliased aggregates return `expr0`, `expr1`. Aliases are not usable in `HAVING`/`ORDER BY`; repeat the expression.
- `FOR UPDATE` + `ORDER BY` fails: call `emptyOrdering()`. `FOR VIEW` + `FOR REFERENCE` throws `dfflib_Utils.InvalidImplementationException`.
- `getCursor`/`getPaginationCursor` throw `dfflib_Utils.InvalidImplementationException` on `GROUP BY` or `FOR UPDATE`.
> Doc gap: the Selectors page names `InvalidCursorQueryException`; no such class exists in v1.0.0, which throws `dfflib_Utils.InvalidImplementationException` (`dfflib_SObjectSelector.cls`, cursor query validation). See https://deloitte-engineering.github.io/dfflib/docs/how/selectors/ vs https://github.com/deloitte-engineering/dfflib-code/releases/tag/v1.0.0.
- `DISTANCE` conditions accept `<` and `>` only.
- `TYPEOF` is only valid for polymorphic lookups and cannot combine with `GROUP BY`.
- `without sharing` Selector calling an inherited base method: see [database-context.md](../concepts/database-context.md).
- Legacy `DataAccess` -> Context mapping: [database-context.md](../concepts/database-context.md).

## Not yet available
- Multiple Selectors per SObjectType (registration is one per SObjectType).

## Migration from fflib
Per Selector; gradual adoption is allowed and legacy `enforceFLS`/`DataAccess` constructions keep working.

Class:
1. Create the `Dfflib_Selector_Config__mdt` record.
2. `extends fflib_SObjectSelector` -> `extends dfflib_SObjectSelector`.
3. `[Application].selector.newInstance()` -> `dfflib.selector.newInstance()`.
4. Add `newInstance( dfflib_Database.Context ctx )` (callers pass the Context), or keep a no-arg static `newInstance()` that passes a default Context (e.g. `FULL`) to the factory. Never set the Context in a constructor: `setContext()` throws `dfflib_Utils.InvalidImplementationException` on a second call, which breaks `dfflib.selector.newInstance( type, ctx )`.
5. Review the `sharing` keyword; `with sharing` is best practice.
6. Add `override` (access modifier) to `getSObjectType()`/`getSObjectFieldList()`.

Methods:
1. Drop the `enforce` Booleans from `newQueryFactory`.
2. `fflib_QueryFactory` -> `dfflib_QueryFactory`.
3. `Database.query( qf.toSOQL() )` -> `this.executeQuery()` (or locator/cursor/aggregate variant).
4. Pass binds via the Map; drop local copies of statics.
5. Remove `without sharing` inner classes and `withSharing` Boolean parameters.

Callers: `SEL_Assets.newInstance().selectX( ids, false )` -> `SEL_Assets.newInstance( dfflib_Database.Context.NONE ).selectX( ids )`.

Tests: remove data creation and `Limits` asserts; add `mockExecuteQuery()` (or aggregate) plus `verify*`/`validate*`.

> Doc gap: the API 65 known issue says `getSObjectType()`/`getSObjectFieldList()` were set to `public` and `protected` (not which is which); the Selectors boilerplate declares both `public override`. See https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#known-migration-issues vs https://deloitte-engineering.github.io/dfflib/docs/how/selectors/. The boilerplate form is used above.

> Doc gap: the invocation matrix says Selectors instantiate or call no other layer; the subselect pattern instantiates one (`new SEL_RoomReservations().addQueryFactorySubselectNoAccessChecks( qf, 'Reservations__r', false )`). See https://deloitte-engineering.github.io/dfflib/docs/how/overview/ vs https://deloitte-engineering.github.io/dfflib/docs/how/selectors/. Instantiating another Selector only to build a subselect is the site pattern.

## Site
- https://deloitte-engineering.github.io/dfflib/docs/how/selectors/
- https://deloitte-engineering.github.io/dfflib/docs/what/selectors/
