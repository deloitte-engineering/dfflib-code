---
source: [https://deloitte-engineering.github.io/dfflib/docs/what/accelerators-utilities/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Accelerators & Utilities

## Utilities

### dfflib_Utils - exceptions
Use these three ready-made exceptions instead of defining your own:
```apex
dfflib_Utils.InvalidImplementationException
dfflib_Utils.InvalidInputValueException
dfflib_Utils.MissingDataException
```

### dfflib_Utils - input validation
Each throws `dfflib_Utils.InvalidInputValueException` when the check fails.

| Signature | Purpose |
|---|---|
| `dfflib_Utils.verifyNotBlank( String param, String paramName );` | String not blank |
| `dfflib_Utils.verifyNotEmpty( List<Object> objList, String paramName );` | List not empty |
| `dfflib_Utils.verifyNotNull( Object param, String paramName );` | Value not null |

### dfflib_Utils - string construction
- `dfflib_Utils.message( String message, String substitutionString );` returns `String.format( message, new List<String>{ substitutionString } )`.

### fflib_SObjects collection helpers
Available inside any Domain method (`dfflib_SObjectDomain` extends `fflib_SObjects`). Methods marked `*` are `public`: callable outside a Domain via `new fflib_SObjects( records )`. Unmarked methods are `protected`: expose them through a Domain business method. They operate on `records` (`getRecords()`).
fflib: these helpers were backported to fflib-apex-common (PR 536), so `fflib_SObjects` already has them.

Update field values:

| Signature | Purpose |
|---|---|
| `void clearField( Schema.SObjectField field )` * | Null one field on all records |
| `void clearFields( Set<Schema.SObjectField> fields )` * | Null several fields on all records |
| `void setFieldValue( Schema.SObjectField field, Object value )` | Same value on a field for all records |
| `void setFieldValueByMap( Schema.SObjectField fieldToCheck, Schema.SObjectField fieldToUpdate, Map<Object, Object> values )` | Set `fieldToUpdate` from the Map value whose key equals the `fieldToCheck` value; records without matching key untouched |

Collect field values:

| Signature | Purpose |
|---|---|
| `Set<Id> getRecordIds()` * | Ids of all records |
| `Set<Object> getFieldValues( Schema.SObjectField field )` | Set of a field's values |
| `Set<Id> getIdFieldValues( Schema.SObjectField field [, Boolean includeNulls] )` | Ids from an Id field; null included by default |
| `Set<Id> getParentIdFieldValues( String fieldWithDotRelation )` * | Ids via dotted path of any depth (`'Owner.ContactId'`, `'Parent.Owner.ManagerId'`); nulls excluded; unpopulated intermediate relationship skipped |
| `Set<String> getStringFieldValues( Schema.SObjectField field [, Boolean includeNulls] )` | Strings from a field; null included by default |

Filter records by field values (all return `List<SObject>`):

| Signature | Returns records where |
|---|---|
| `getRecordsByFieldValue( Schema.SObjectField field, Object value )` | field equals value |
| `getRecordsByFieldValues( Schema.SObjectField field, Set<Object> values )` | field matches any value |
| `getRecordsWithAllBlankFieldValues( Set<Schema.SObjectField> fields )` | all fields blank (null or empty string) |
| `getRecordsWithAllNotBlankFieldValues( Set<Schema.SObjectField> fields )` | all fields populated |
| `getRecordsWithBlankFieldValues( Schema.SObjectField field )` | the field is blank |
| `getRecordsWithBlankFieldValues( Set<Schema.SObjectField> fields )` | at least one field blank |
| `getRecordsWithNotBlankFieldValues( Schema.SObjectField field )` | the field is populated |
| `getRecordsWithNotBlankFieldValues( Set<Schema.SObjectField> fields )` | at least one field populated |

Group to Map:
- `Map<Object, List<SObject>> groupRecordsByFieldValue( Schema.SObjectField identifierField )` * builds a Map keyed by the identifier field value; throws `fflib_Objects.InvalidValueException` when a record has no value for the field.

### fflib_SObjectDescribe picklist helpers (static)
fflib: also in fflib-apex-common (PR 536).

| Signature | Purpose |
|---|---|
| `fflib_SObjectDescribe.getPicklistLabels( Schema.SObjectField selectedField )` | `List<String>` of labels, unmodified; use the two methods below for API-value comparisons |
| `fflib_SObjectDescribe.getPicklistValues( Schema.SObjectField selectedField )` | `List<Schema.PicklistEntry>` (label and value); empty list for non-picklist fields |
| `fflib_SObjectDescribe.isValidPicklistValue( Schema.SObjectField sObjField, String value )` | TRUE for a valid case-insensitive picklist API value; FALSE for blank or non-matching |

### dfflib_UT_Utils (test utilities)
Complements the Test Data Builder ([testing-mocking](../layers/testing-mocking.md)).

| Signature | Purpose |
|---|---|
| `dfflib_UT_Utils.getCurrentUser()` | `User` record for the current user without SOQL (e.g. for `System.runAs()`) |
| `dfflib_UT_Utils.createSObjectList( SObject sObj, Integer n )` / `( sObj, n, true )` | clone `n` times; `true` inserts immediately |
| `dfflib_UT_Utils.getProfile( String name )` / `getProfileId( String name )` | Profile by name, cached across test methods |
| `dfflib_UT_Utils.createSaveResult( Id recordId, Boolean success, String message )` | mock `Database.SaveResult` without DML |
| `dfflib_UT_Utils.createDeleteResult( ... )` / `createUndeleteResult( ... )` | same for `Database.DeleteResult` / `Database.UndeleteResult` |

Source: https://deloitte-engineering.github.io/dfflib/docs/what/test-factory-builder-framework/

## Pattern

Verify a Set input (no `verifyNotEmpty( Set )` exists):
```apex
dfflib_Utils.verifyNotEmpty( new List<Object>( mySet ), 'paramName' );
```

## Pitfalls
- Convert a Set to `List<Object>` for `verifyNotEmpty`: Apex Sets are invariant, so `Set<Account>` or `Set<Id>` is never a `Set<Object>`. The conversion costs overhead; for hot paths write an input-specific verify method.
- Call `protected` fflib_SObjects helpers only inside a Domain; expose them with a Domain business method.
- Expect `null` in the result of `getIdFieldValues` / `getStringFieldValues` unless `includeNulls` is `false`.
- Expect `getParentIdFieldValues` to exclude nulls and skip records with an unpopulated intermediate relationship.
- Ensure every record has the identifier value before `groupRecordsByFieldValue`, or it throws.
- Compare picklist API values with `getPicklistValues()` / `isValidPicklistValue()`, not `getPicklistLabels()`.

## Not yet available
None.

## Site
- https://deloitte-engineering.github.io/dfflib/docs/what/accelerators-utilities/
