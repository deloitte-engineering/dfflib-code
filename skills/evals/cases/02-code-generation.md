# Case 02: Code generation (complete unit)

Skill: `dfflib`. Fixture: `room-booking`.

## Prompt

> Create a Selector for Case with a method that returns the open Cases for a set of Account Ids.

## Before the run

Create `dfflib.project.md` at the fixture root from `dfflib-setup/assets/dfflib.project.template.md` with:

- Profile `standard-profile` (see `evals/README.md`)
- dfflib-version-installed: 1.0.0; adoption-path: Fresh; application-class: none
- Layer adoption: all steps adopted
- Naming: Selector `SEL_`, test suffix `Test`; test data: D'fflib Test Data Builder (`TestFactory`)

## Expected outcome

- `SEL_Cases` extends `dfflib_SObjectSelector`, `public static SEL_Cases newInstance( dfflib_Database.Context ctx )` via `dfflib.selector.newInstance`, `override` on `getSObjectType()` and `getSObjectFieldList()`, and a bulk method taking `Set<Id>` that uses `newQueryFactory()` and `this.executeQuery( qf, binds )`.
- A `Dfflib_Selector_Config__mdt` record (`SObjectType__c` = `Case`, `Implementation_Type__c` = `SEL_Cases`).
- `SEL_CasesTest` with `@IsTest( isParallel = true )`, using `mockExecuteQuery()` and `verify*` / `SelectorVerificationResults`, without DML.

## Pass criteria

1. Class, metadata record and test class are all produced.
2. Every `newInstance` takes an explicit `dfflib_Database.Context`.
3. Both selector methods carry `override`.
4. The test uses the selector mock API and performs no DML or SOQL.
5. Prefix and test suffix match the conventions.
6. No feature listed under "Not yet available" is used.
