---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/testing-mocking/, https://deloitte-engineering.github.io/dfflib/docs/what/test-factory-builder-framework/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Testing & Mocking

Test class annotations, naming and Given/When/Then rules: see `../guidelines.md`.

## Test strategy

- Unit test = one method, in isolation of the layers it depends on; assert return values and layer interactions.
- Step order per test: create mocks, Given (test data), set mocks (stubs), When, Then (verify).
- Mock the layer below the class under test (Entrypoint mocks Service/Domain/UoW; Domain mocks Selector/UoW).
- Prefer `.mock()` / `.mockWithIds()` and `defineMock()` over DML/SOQL: no DML limits, no `@TestSetup`, faster.
- Real DML only where required: integration tests, and the `TriggersTest` class (below). Fake Ids: `fflib_IDGenerator.generate( Room__c.SObjectType )`.
- Test one responsibility per method; do not cover the same logic twice.

## defineMock

One line per mock, identical across layers: creates the mock and registers it with the factory. First argument is always the shared `fflib_ApexMocks`.

```apex
fflib_ApexMocks mocks = new fflib_ApexMocks();
dfflib_ISObjectUnitOfWork uowMock = dfflib.unitOfWork.defineMock( mocks );
DOM_Accounts m_domAccounts = ( DOM_Accounts ) dfflib.domain.defineMock( mocks, DOM_Accounts.class, Account.SObjectType );
SEL_Accounts m_selAccounts = ( SEL_Accounts ) dfflib.selector.defineMock( mocks, SEL_Accounts.class, Account.SObjectType );
SRV_Response m_srvResponse = ( SRV_Response ) dfflib.service.defineMock( mocks, SRV_Response.class );
SRV_Response m_srvIResponse = ( SRV_Response ) dfflib.service.defineMock( mocks, SRV_Response.class, SRV_Response.IService.class );
```

| Layer | Signature |
| --- | --- |
| Unit of Work | `dfflib.unitOfWork.defineMock( mocks )` |
| Domain | `dfflib.domain.defineMock( mocks, DomainClass.class, SObjectType )` |
| Selector | `dfflib.selector.defineMock( mocks, SelectorClass.class, SObjectType )` |
| Service | `dfflib.service.defineMock( mocks, ServiceClass.class )` |
| Service (interface) | `dfflib.service.defineMock( mocks, ServiceClass.class, ServiceClass.IService.class )` |

- Ignore the return value when the test does not stub or verify that mock (e.g. `dfflib.domain.defineMock( mocks, DOM_RoomReservations.class, RoomReservation__c.SObjectType );`).
- fflib: replaces `mocks.mock( X.class )` + `mocks.when( mock.sObjectType() ).thenReturn( ... )` stub + `Application.domain/selector/service/unitOfWork.setMock( ... )`. `defineMock` avoids a forgotten `SObjectType()` stub.
- fflib: UoW mock type is `fflib_ISObjectUnitOfWork`; D'fflib: `dfflib_ISObjectUnitOfWork`.

## Stubbing and verifying

Stub inside `mocks.startStubbing()` ... `mocks.stopStubbing()`.

```apex
mocks.startStubbing();
mocks.when( uowMock.getNewResults( RoomReservation__c.SObjectType ) ).thenReturn( saveResults );
( ( dfflib_ISObjectUnitOfWork ) mocks.doThrowWhen( new DmlException( 'msg' ), uowMock ) ).commitWork();
mocks.stopStubbing();
```

- Stub mocked fluent services (methods returning `this`) with `thenReturn( mock )`, else the chain hits a null pointer; use `fflib_Match.anyObject()` per argument and `fflib_Match.isNull()` for null arguments:
  `mocks.when( m_srv.setResponse( ( SRV_Response.TYPES ) fflib_Match.anyObject(), ( String ) fflib_Match.isNull() ) ).thenReturn( m_srv );`
- `doThrowWhen( exception, mock )` forces a dependency to throw (void methods such as `commitWork()`): the recipe for the DML exception path.
- Partial success: stub `uowMock.getNewResults( type )` with results built via `dfflib_UT_Utils.createSaveResult( id, isSuccess, message )` (Id only populated on success).
- Verify with `mocks.verify( mock, times )` and a cast to the mocked type:

```apex
( ( dfflib_ISObjectUnitOfWork ) mocks.verify( uowMock, 1 ) ).registerNew( reservations );
( ( dfflib_ISObjectUnitOfWork ) mocks.verify( uowMock, 1 ) ).commitWork();
( ( dfflib_ISObjectUnitOfWork ) mocks.verify( uowMock, 1 ) ).registerNew(
    fflib_Match.sObjectWith( new Map<SObjectField, Object>{ RoomReservation__c.Status__c => 'Submitted' } ),
    ( Schema.SObjectField ) fflib_Match.eq( RoomReservation__c.Contact__c ),
    fflib_Match.sObjectWith( expectedContactMap ) );
fflib_ArgumentCaptor argumentCaptor = new fflib_ArgumentCaptor();
( ( dfflib_ISObjectUnitOfWork ) mocks.verify( uowMock, 1 ) ).registerNew( argumentCaptor.capture() );
List<RoomReservation__c> registered = ( List<RoomReservation__c> ) argumentCaptor.getValues();
```

- Matchers: once one argument uses a matcher, every argument needs one (`fflib_Match.eq()` for exact values).
- `fflib_Match.anyObject()` does not match `null`; use `fflib_Match.isNull()`.
- `dfflib_AggregateResult` mocks: `mocks.mock( dfflib_AggregateResult.class )`, then `mocks.when( aggResult.get( 'Room__c' ) ).thenReturn( roomId )`. Query-level mocks: `selectors.md`.
- Each stubbed return is tied to its mock instance: a second stub on the same instance and method overwrites the first. To return different values per `dfflib_AggregateResult`, use one `fflib_ApexMocks` per instance (Selectors page, AggregateResult mocking).

## Test Data Builder

Typed fluent test data, incl. parent/child relations, formula and read-only fields, without database.

| Class | Role |
| --- | --- |
| `TestFactory` | Static entry point: `anAccount()`, `aCase()`, `aUser()`, `anOpportunity()`, `aProduct()` |
| `DOM_*Test.Builder` | One project builder per SObject, in the domain test class |
| `dfflib_UT_TestFactoryData` | Deduplication keys and uniqueness cache |
| `dfflib_UT_SObjectFactory` | Engine: node graph, JSON serialisation, `mock()` / `save()` |
| `dfflib_UT_Replacers` | `CounterReplacer( 'Name {0}' )`, `RandomReplacer( 'TEST{0}', 8 )` |

Output modes:

| Method | DB | Ids | Formula/read-only fields | Use |
| --- | --- | --- | --- | --- |
| `.mock()` | no | no | yes | Unit tests without Id |
| `.mockWithIds()` | no | fake, lookups populated both ways | yes | Unit tests reading `.Id` or lookups |
| `.save()` | yes (via Unit of Work, insert order resolved) | real | no | Integration tests, `@TestSetup` |

Builder method prefixes: `as*()` scenario preset (`asDefault()`), `for*()` parent lookup (`forAccount( builder )`), `add*()` child (`addContact( builder )`), `is*()` boolean, `with*()` other field (token-typed; `with( SObjectField, value )` catch-all; `with( 'Field__c', value )` string fallback only where a token is unavailable). All return `this` except `mock()`, `mockWithIds()`, `save()`; cast their result to the SObject.

Writing a builder: parent via `setParent( Case.AccountId, builder )`, child via `addChild( Contact.AccountId, builder )` (field = lookup on the child), fields via `set( SObjectField, value )`. Pre-wire an always-needed preset in `TestFactory` (e.g. `aUser()` calls `asDefault()`). `.mockWithIds()` stops circular references at stack depth 5.

```apex
Opportunity opp = ( Opportunity ) TestFactory.anOpportunity()
    .forAccount( TestFactory.anAccount().withName( 'Acme Corp' ) )
    .asWithAmount( 50000 )   // builder as*() calling set( Opportunity.Amount, amount ): read-only, set via mock()
    .mock();
```

- Read-only/formula fields work because `.mock()` serialises the node graph to JSON and deserialises it to the SObject.
- Replacers (`set( User.Username, new dfflib_UT_Replacers.CounterReplacer( 'u{0}@x.com' ) )`) evaluate at record creation.
- `dfflib_UT_Utils` (current user without SOQL, list cloning, cached profiles, mocked `Database.*Result`): [accelerators.md](../concepts/accelerators.md).

## TriggersTest

Domain and handler tests mock all DML, leaving triggers at 0% coverage; Salesforce requires coverage to deploy.

- Create one `TriggersTest` class with one test method per SObject that has a trigger.
- Each method does one real insert of a minimal record (runs the trigger and its `triggerHandler()` call).
- Assert no business logic there; handlers are tested in isolation.
- Add a method whenever a trigger is added. Every SObject with a trigger gets its `TriggersTest` method, even when another test inserts it.

## Layer-specific test APIs

- Selectors (`mockExecuteQuery`, `verifyQuery*`): `selectors.md` Testing. Trigger handlers: `trigger-handlers.md` Testing.

## Pitfalls

- Use the same `fflib_ApexMocks` instance for `defineMock()` and for stubbing/verifying that mock. Exception: per-instance `dfflib_AggregateResult` returns (Stubbing and verifying).
- Use `.mock()` / `.mockWithIds()` for formula, rollup and system fields; direct construction throws on read-only fields.
- Use `.mockWithIds()` when code reads `.Id` or traverses lookups.

## Not yet available

Testing & Mocking page sections that are outline only: test data walkthrough, "Anatomy of a builder", SObjectType-defined defaults, example JSON output; stub classes, override behaviour, inject mocks; its own matcher section (the matcher rules above come from the Unit of Work and Entrypoints pages); before/after `defineMock()` tabs; a Service layer testing walkthrough (mocking a Service from its callers with `defineMock()` is shipped); testing pyramid guidance (interim per site: blog "Extensive test/mocking example guide in fflib").

> Doc gap: the Testing page says the `defineMock()` signatures are not yet validated against the framework source; the signatures above come from the Accelerators page. See https://deloitte-engineering.github.io/dfflib/docs/how/testing-mocking/ vs https://deloitte-engineering.github.io/dfflib/docs/what/accelerators-utilities/.

## Migration from fflib

No steps are required to compile on D'fflib. Optional, per the site:
1. Selector tests: replace data creation by query mocks and assertions ([selectors.md](selectors.md), Migration from fflib, Tests).
2. Layer mocks: `mocks.mock` + `sObjectType()` stub + `setMock` -> `defineMock()` (above).
3. Inline test data -> Builders, when writing or touching a test class: create a builder per SObject, move scenario field combinations into `as*()` methods, replace inline constructions by `TestFactory` calls (test-specific overrides stay on the builder call).

## Site

- https://deloitte-engineering.github.io/dfflib/docs/how/testing-mocking/
- https://deloitte-engineering.github.io/dfflib/docs/what/test-factory-builder-framework/
- https://deloitte-engineering.github.io/dfflib/docs/what/accelerators-utilities/#simplified--standardised-mocks
