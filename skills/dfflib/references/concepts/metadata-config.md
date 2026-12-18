---
source: [https://deloitte-engineering.github.io/dfflib/docs/what/metadata-driven/, https://deloitte-engineering.github.io/dfflib/docs/how/get-started/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Metadata-driven configuration

Layer registrations live in custom metadata records, not in a central Application class. Each developer adds a separate record, so there is no shared class to conflict on. D'fflib only reads and constructs the SObjectTypes requested.

## Factory

`dfflib` is auto-included on install; do not create an Application class.

```apex
public with sharing class dfflib{
    public static final dfflib_Application.UnitOfWorkFactory unitOfWork = new dfflib_Application.UnitOfWorkFactory();
    public static final dfflib_Application.SelectorFactory selector = new dfflib_Application.SelectorFactory();
    public static final dfflib_Application.DomainFactory domain = new dfflib_Application.DomainFactory( selector );
    public static final dfflib_Application.ServiceFactory service = new dfflib_Application.ServiceFactory();
}
```

- Use camelCase members: `dfflib.unitOfWork`, `dfflib.selector`, `dfflib.domain`, `dfflib.service`.
- fflib: `Application.UnitOfWork`, `Application.Selector`, `Application.Domain`, `Application.Service` (PascalCase, hand-maintained maps).
- Factory `newInstance()` methods accept a `dfflib_Database.Context` (see [database-context](database-context.md)).
- An Anonymous Apex script that creates records from an existing Application class is on the Get started page (anchor `migrate-metadata-creation-script`).

## Types

| Type | Fields | Meaning |
| --- | --- | --- |
| `Dfflib_Domain_Config__mdt` | `SObjectType__c`, `Implementation_Type__c`, `Is_Trigger_Disabled__c` | Domain per SObject; `Implementation_Type__c` is the Constructor inner class path, e.g. `DOM_RoomReservations.Constructor` |
| `Dfflib_Selector_Config__mdt` | `SObjectType__c`, `Implementation_Type__c` | Selector class per SObject, e.g. `SEL_RoomReservations` |
| `Dfflib_Service_Config__mdt` | `Interface_Type__c`, `Implementation_Type__c` | Class implementing a Service interface, or a non-interface Service. `Interface_Type__c` e.g. `SRV_RoomReservations` or `SRV_RoomReservations.IService` |
| `Dfflib_UOW_Config__mdt` | `SObjectType__c`, `SortOrder__c` | Unit of Work DML sequence, used when `newInstance()` gets no `List<SObjectType>` |
| `Dfflib_Config__mdt` | JSON sample-data field (see below) | Optional base data for D'fflib unit tests on `ContactRequest` and `Solution` |

All types also have the standard `MasterLabel` (label shown in Setup) and `DeveloperName`.

- `SortOrder__c`: ascending for insert/update/undelete, reverse for delete. Give parents lower values than children, e.g. `Contact` 10, `Room__c` 20, `RoomReservation__c` 30.
- An explicit `List<SObjectType>` passed to the Unit of Work overrides this config; other types then throw.
- `Dfflib_Config__mdt`: only the first record is used, so keep 0 or 1. The JSON is cloned per sample record in D'fflib's unit tests; leave fields blank to keep defaults. Use it when required fields or validation rules break `ContactRequest`/`Solution` inserts (`REQUIRED_FIELD_MISSING`, `FIELD_CUSTOM_VALIDATION_EXCEPTION`).

## DeveloperName rules

- `DeveloperName` cannot contain `___`: write custom SObjectTypes with `__c` as `_c`, e.g. `RoomReservation__c` -> `RoomReservation_c`.
- Domain/Selector/UOW records: name after the SObject API name (e.g. `RoomReservation_c`).
- Service records: name after the interface/class, e.g. `SRV_RoomReservations`.
- Max 40 characters, alphanumeric and underscores, starts with a letter (from the script's naming logic on Get started).

## Record templates

The site shows XML only for `Dfflib_Config__mdt` (file `Dfflib_Config.Default.md-meta.xml`):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomMetadata xmlns="http://soap.sforce.com/2006/04/metadata" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
    <label>Default</label>
    <protected>false</protected>
    <values>
        <field>Test_Solution_Sample_Record_Data__c</field>
        <value xsi:type="xsd:string">{"SolutionName":"SolutionName","IsPublished":false,"Status":"Draft"}</value>
    </values>
</CustomMetadata>
```

> Doc gap: no XML record is shown for `Dfflib_Domain_Config__mdt`, `Dfflib_Selector_Config__mdt`, `Dfflib_Service_Config__mdt` or `Dfflib_UOW_Config__mdt`; only field tables. See https://deloitte-engineering.github.io/dfflib/docs/what/metadata-driven/ vs https://deloitte-engineering.github.io/dfflib/docs/how/domains/ (and the Selectors, Services, Unit of Work HOW pages). Create records from those field tables or generate them with the Get started script.

> Doc gap: the site does not name the JSON field for `ContactRequest` sample data; the XML example sets only `Test_Solution_Sample_Record_Data__c` for `Solution`. See https://deloitte-engineering.github.io/dfflib/docs/how/get-started/ (Failing unit tests) vs https://deloitte-engineering.github.io/dfflib/docs/what/metadata-driven/. The v1.0.0 package source defines `Test_Contact_Request_Sample_Record_Data__c` on `Dfflib_Config__mdt`: https://github.com/deloitte-engineering/dfflib-code/tree/v1.0.0/force-app/metadata-driven-application/objects/Dfflib_Config__mdt/fields

## Rules

- Register one Domain and one Selector per SObjectType. `SObjectType__c` is unique on `Dfflib_Domain_Config__mdt` and `Dfflib_UOW_Config__mdt`, across all packages. On `Dfflib_Selector_Config__mdt` it is not unique: with several records the factory uses the first one returned (`dfflib_Application.cls`, `getSelectorConfig`), so keep one.
> Doc gap: the FAQ says `SObjectType__c` is unique on Domain and Selector config; the v1.0.0 Selector config field has `<unique>false</unique>`. See https://deloitte-engineering.github.io/dfflib/docs/faq/ vs https://github.com/deloitte-engineering/dfflib-code/tree/v1.0.0/force-app/metadata-driven-application/objects.
- Registration resolves `dfflib.domain.newInstance()` (and the trigger handler), `dfflib.selector.newInstance()`, `dfflib.service.newInstance()` and `dfflib.unitOfWork.newInstance()`.
- Domain keys must be SObjectTypes (the script skips other keys).
- Keep Domain/Selector records in the business package that owns the SObject; cross-package ones go in a core package or the unpackaged folder.
- Record deployments are independent per developer; do not recreate a central class.

## Not yet available

- `Is_Trigger_Disabled__c` on `Dfflib_Domain_Config__mdt` exists but has no effect; do not rely on it to disable triggers.
- Multiple Domains or Selectors per SObjectType (package-specific implementations).
- Trigger Handler registration in metadata (still registered from the Domain class).

## Site

- https://deloitte-engineering.github.io/dfflib/docs/what/metadata-driven/
- https://deloitte-engineering.github.io/dfflib/docs/how/get-started/
