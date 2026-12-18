---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/domains/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Domains

## Responsibilities

A Domain centralises constants, validations, rules and business logic for ONE SObject.

- Constants: picklist values and other SObject-specific hardcoded strings as `public static final`.
- Operations on the fixed set of records the Domain was instantiated with.
- SObject-specific business logic: validation, calculation, initiation (e.g. `markAsCancelled()`).
- Host the SObject's trigger handlers (owner: [trigger-handlers.md](trigger-handlers.md)).

Called by: Entrypoints, Services, Trigger. Calls: Selectors. Registers on a Unit of Work passed in (caution cell in the matrix).
Domain vs Service: see [overview.md](overview.md).

## Decision rules

- One clear responsibility per method; limit to one SObjectType.
- Keep methods caller agnostic: [overview.md](overview.md), Placement procedure step 8.
- Bulkify every method.
- Receive the Unit of Work from the caller and only register records on it; the caller owns creation and commit. Exception: the trigger-handler Domain constructor creates its Unit of Work with `dfflib.unitOfWork.newInstance( Context )` and passes it to `super( ... )`.
- Calling a Service from a Domain is generally a sign to move the logic up into a Service.
- Sharing: see [services.md](services.md), Decision rules.
- Prefix statics by type/category (e.g. `TYPE_SINGLE`, `STATUS_CLOSED`), grouped alphabetically or in process order.
- Instantiate via the Domain's static `newInstance()` and chain the method: `DOM_RoomReservations.newInstance( reservations ).validateRecords();`
- Type an empty list (`new List<RoomReservation__c>()`, not `List<SObject>`): the framework derives the SObjectType from it.
- Use inherited collection utilities instead of hand-written loops (table below).
- Factory style (static `newInstance()` or direct `dfflib.domain.newInstance()`): [services.md](services.md), Pattern.
- Mock through the Apex Stub API; no `IDomain` interface needed.

## API (signatures)

Base class: `dfflib_SObjectDomain` extends `fflib_SObjects` extends `fflib_Objects`.

```apex
public with sharing class DOM_RoomReservations extends dfflib_SObjectDomain{
    public DOM_RoomReservations( List<RoomReservation__c> sObjectList ){
        super( sObjectList, dfflib.unitOfWork.newInstance( dfflib_Database.Context.FULL ) );
        // Register handlers
    }
    public static DOM_RoomReservations newInstance(){ return newInstance( new List<RoomReservation__c>() ); }
    public static DOM_RoomReservations newInstance( List<RoomReservation__c> sObjectList ){
        return ( DOM_RoomReservations ) dfflib.domain.newInstance( sObjectList );
    }
    public class Constructor implements dfflib_SObjectDomain.IConstructable{
        public dfflib_SObjectDomain construct( List<SObject> sObjectList ){
            return new DOM_RoomReservations( ( List<RoomReservation__c> ) sObjectList );
        }
    }
}
```

- `newInstance()` variants: `( List<SObject> )` default; `( Set<Id> )` optional (be aware of the query performed internally); no-arg for empty scope. Untyped list: `dfflib.domain.newInstance( List<SObject>, SObjectType )` (every record taken as that type).
- `Constructor` may implement `IConstructable` or `IConstructable2`.
- `getRecords()` returns the scope; cast to the concrete list type.
- Constructor `super( records, dfflib.unitOfWork.newInstance( Context ) )`: the Context applies to all trigger handler DML and enables the Handler Framework (like `enableTriggerState()`, keeps the Domain instance consistent across trigger events). Pass a Context, see [../concepts/database-context.md](../concepts/database-context.md).
- Direct factory: `( ( DOM_RoomReservations ) dfflib.domain.newInstance( reservations ) ).validateRecords();`
- Factory (`dfflib.domain`) flow: return mock instance if set -> read `Dfflib_Domain_Config__mdt` -> instantiate the `Constructor` class and call `construct()` -> Domain constructor calls the `dfflib_SObjectDomain` constructor.
- Register every Domain in `Dfflib_Domain_Config__mdt` (`SObjectType__c`, `Implementation_Type__c` = `DOM_RoomReservations.Constructor`): fields, DeveloperName rules and `dfflib` factory in [../concepts/metadata-config.md](../concepts/metadata-config.md).

Inherited collection utilities (`getRecordIds()`, `getFieldValues()`, `getRecordsByFieldValue()`, `groupRecordsByFieldValue()`, `setFieldValue()`, ...; mostly `protected`, usable inside Domain methods): signatures in [../concepts/accelerators.md](../concepts/accelerators.md).

## Pattern

```apex
public static final String TYPE_SINGLE = 'Single';   // constants, prefixed by category

public void validateRecords(){
    List<RoomReservation__c> reservations = ( List<RoomReservation__c> ) getRecords();
    for( Integer i = 0, j = reservations.size(); i < j; i++ ){
        RoomReservation__c res = reservations[ i ];
        dfflib_Utils.verifyNotNull( res.Room__c, 'Room' );
        if( res.CheckOutDate__c <= res.CheckInDate__c ){
            throw new dfflib_Utils.InvalidInputValueException( MSG_INVALID_DATE_RANGE );
        }
    }
}

public void markAsCancelled(){
    setFieldValue( RoomReservation__c.Status__c, STATUS_CANCELLED );
}
```

## Testing

- Test a Domain like a regular Apex class: in-memory records plus optional Domain-specific Test Data Builders (guideline: place the builders in the Domain test class; project-specific).
- Pass a typed list to `newInstance()`; assert exception type and message.
- Generic `defineMock` and the Builder framework: [testing-mocking.md](testing-mocking.md). Trigger handler tests and `runHandler()`: [trigger-handlers.md](trigger-handlers.md).

```apex
RoomReservation__c res = ( RoomReservation__c ) TestFactory.aRoomReservation()
    .asDefault().forContact( TestFactory.aContact().asDefault() ).mockWithIds();
try{
    DOM_RoomReservations.newInstance( new List<RoomReservation__c>{ res } ).validateRecords();
    System.Assert.fail( 'Expected dfflib_Utils.InvalidInputValueException to be thrown' );
} catch( Exception ex ){
    System.Assert.areEqual( 'dfflib_Utils.InvalidInputValueException', ex.getTypeName(), 'Unexpected exception type' );
}
```

## Pitfalls

- Untyped empty list (`List<SObject>`) loses the SObjectType.
- Missing `Dfflib_Domain_Config__mdt` record: the factory cannot resolve the Domain.
- Domain constructor without a Unit of Work and Context, and the doc gap on the constructor Context: see [trigger-handlers.md](trigger-handlers.md), Pitfalls.

## Not yet available

- `Is_Trigger_Disabled__c` on `Dfflib_Domain_Config__mdt`: field exists but has no effect yet.
- Metadata-based trigger-handler registration; multiple Domains per SObjectType.

## Migration from fflib

Prerequisite: D'fflib extensions installed (get-started).

Required:
1. Create the `Dfflib_Domain_Config__mdt` record.
2. `extends fflib_SObjectDomain` -> `extends dfflib_SObjectDomain`.
3. `[Application].domain.newInstance()` -> `dfflib.domain.newInstance()` (fflib: `Application.domain.newInstance( sObjectList )`).

Optional:
1. Move `on*` hook logic into trigger handlers, including the constructor change: [trigger-handlers.md](trigger-handlers.md), Migration from fflib.
2. Replace hand-written Id/group/field-set loops with the inherited collection utilities.

## Site

https://deloitte-engineering.github.io/dfflib/docs/how/domains/
