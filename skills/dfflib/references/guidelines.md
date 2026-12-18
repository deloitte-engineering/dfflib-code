---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/guidelines/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Guidelines

## Project consistency first
The page states these are recommendations, not strict rules. Apply the project's existing conventions first; where none exist, agree one approach, document it centrally and apply it consistently. Guidelines cover hygiene and maintainability only, not spacing or formatting.

## Naming defaults
Prefix related classes to group them; postfix test classes to keep them beside the class under test.

| Layer/Type | Prefix |
|---|---|
| Domain | `DOM_` |
| Selector | `SEL_` (site examples; see doc gap) |
| Service | `SRV_` |
| Incoming API (Service) | `SRVi_` |
| Outgoing API (Service) | `SRVo_` |
| Entrypoint: Flow | `Flow_` |
| Entrypoint: LWC, Aura, VF controller | `CTRL_` |
| Entrypoint: Batch | `Batch_` |
| Entrypoint: Queueable | `Queue_` |
| Entrypoint: Schedulable | `Sched_` |
| Test class | postfix `Test` (e.g. `DOM_RoomsTest`) |

- Keep class names distinct from SObject names (page example: plural `Accounts` Domain vs singular `Account` SObject).
> Doc gap: the Guidelines naming table omits Selectors; every site example uses `SEL_` (`SEL_Accounts`, `SEL_Rooms`). See https://deloitte-engineering.github.io/dfflib/docs/how/guidelines/ vs https://deloitte-engineering.github.io/dfflib/docs/how/selectors/.
- Packaged sfdx structures benefit less from prefixes; the page still recommends them.

## Coding
- Write minimal, DRY code; comment *why*, drop comments that state the obvious; assign a repeatedly referenced element (`input[0]`) to a local variable.
- Introduce interfaces or abstract classes only when they add real value.
- Keep one goal per method (SRP); mock other layers in unit tests.
- Bulkify everything and keep it reusable, even when not yet required (no `input[0]` in Invocable Methods).
- Order variables and methods alphabetically, or by logic sequence when methods chain.
- Start Domain statics with their grouping so related ones sort together: `STATUS_OPEN`, `RECTYPE_DEVNAME_CUSTOMER`.
- Use the most performant collection operation by default, even for 5 records:

```apex
for( Integer i = 0, j = accList.size(); i < j; i++ ){
    Account a = accList[ i ];
}
```
- Iterate indexed lists with this for-loop (page: up to 75% faster than for-each); use for-each for Sets only.
- Fetch list items with `accList[ i ]` (up to 50% faster than `.get( i )`).
- Skip `containsKey` when data allows a direct `Map.put` (page: up to 17% faster with no duplicates).
- Build multi-level Maps by fetching the 2nd level and null-checking instead of `containsKey`:

```apex
List<Account> accountsOfRecType = accountsByRecTypeDevName.get( acc.RecordType.DeveloperName );
if( accountsOfRecType == null ){
    accountsByRecTypeDevName.put( acc.RecordType.DeveloperName, new List<Account>{ acc } );
} else{
    accountsOfRecType.add( acc );
}
```

## Test classes
- Structure each test method with comments:
```apex
@IsTest
private static void testMethodName(){
// Create mocks
// Given - create data
// Set mocks
// When - perform test
// Then - validate ...
}
```
- Mock other layers so each test class keeps one focus; end-to-end checks belong to regression tests. Trigger unit tests may optionally serve as regression tests.
- Assert with the `System.Assert` class (`Assert.fail()`, `Assert.isNull()`, `Assert.isTrue()`), not the catch-all `System.assertEquals()`.
- Drop default `Test.startTest()` / `Test.stopTest()`: with mocking they no longer reset limits after data creation. Keep them only to force Async processes to complete before asserting.
- Declare test classes `private with sharing` (consistency, best practice, code scan compliance; `private` prevents accidental exposure).
- Annotate test classes with `@IsTest( isParallel = true )`.
> Doc gap: `isParallel = true` is absent from the Guidelines test rules but used in the Testing & Mocking example and named as a benefit on Database context. See https://deloitte-engineering.github.io/dfflib/docs/how/guidelines/ vs https://deloitte-engineering.github.io/dfflib/docs/how/testing-mocking/.

## Site
- https://deloitte-engineering.github.io/dfflib/docs/how/guidelines/
