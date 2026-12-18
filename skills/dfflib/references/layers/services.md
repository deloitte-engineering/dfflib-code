---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/services/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Services

## Responsibilities

- Business logic that fits no single SObject: multi-SObject processes (invoice generation, lead conversion), reusable agnostic logic (data cleansing, email service), incoming and outgoing integrations, heavy processes split into modular classes.
- One Service = one process, owned end-to-end, unaware of who started it.
- Called by: API, Entrypoints, Batch `execute()`, other Services (with caution). Calls: Selectors, Domains, Services (with caution), Unit of Work (with caution). See [overview.md](overview.md) for the matrix.

## Decision rules

- Place cross-SObject, reusable, large or likely-to-grow logic here; Domain vs Service decision and multiple Services per process: [overview.md](overview.md).
- Make methods single-responsibility, robust (open-closed principle), caller-agnostic (see [overview.md](overview.md), Placement procedure step 8).
- Bulkify: accept `Set<Id>` or `List<SObject>`.
- Sharing: generally `with sharing`; `inherited sharing` may fit better for agnostic Services.
- Outgoing integration / called Service: receive a Unit of Work, only register records, never commit (not even Log records; avoids 'uncommitted work pending' errors).
- Incoming integration: initiate and commit the Unit of Work internally (a create-and-commit caller in [unit-of-work.md](unit-of-work.md), Responsibilities).
- Service -> Service: only with caution; avoid circular dependencies and side effects.
- Interface is optional: no framework need for `IService`. Add one only when different implementations are likely (e.g. `SRV_OpportunityRenewal` per country or product family) to swap via dependency injection. Examples with interfaces predate the Apex Stub API.
- Naming prefixes (`SRV_`, `SRVi_` incoming, `SRVo_` outgoing): see [../guidelines.md](../guidelines.md), Naming defaults.

## API (signatures)

The Service layer has no standard or advanced framework methods; the only requirement is a static factory method.

| Member | Notes |
| --- | --- |
| `public static SRV_X newInstance()` | Casts `dfflib.service.newInstance( SRV_X.class )`; enables mocking. Optional for an incoming API Service class (called by the platform only) |
| `dfflib.service.newInstance( Type )` | Framework factory; returns `Object`, cast required. fflib: `Application.service.newInstance( Type )` |

Factory resolves: returns a mock if one was set; else reads `Dfflib_Service_Config__mdt`; instantiates the class; returns it. Registration fields and the `dfflib` factory: [../concepts/metadata-config.md](../concepts/metadata-config.md).

## Pattern

Context passing: a Service registers into a received `dfflib_ISObjectUnitOfWork`; pass a Database Context where data access is configured, see [../concepts/database-context.md](../concepts/database-context.md).

Boilerplate (outgoing/internal Service):

```apex
public with sharing class SRV_RoomReservations{
    public static SRV_RoomReservations newInstance(){
        return ( SRV_RoomReservations ) dfflib.service.newInstance( SRV_RoomReservations.class );
    }

    // Service methods and implementation....
}
```

Caller (Entrypoint or Batch owns UoW construction and commit):

```apex
dfflib_ISObjectUnitOfWork uow = dfflib.unitOfWork.newInstance( dfflib_Database.Context.FULL );
SRV_RoomReservations.newInstance().confirmReservation( reservationIds, uow );
uow.commitWork();
```

Incoming integration (no `newInstance()` needed):

```apex
@RestResource( UrlMapping = '/Room/Cancellation/*' )
global with sharing class SRVi_RoomCancellation{
    @HttpPost
    global static void handleRequest(){
        // Integration magic
    }
}
```

Register each Service in `Dfflib_Service_Config__mdt` (`Interface_Type__c` = the class, or its interface; `Implementation_Type__c` = the class): fields and DeveloperName rules in [../concepts/metadata-config.md](../concepts/metadata-config.md). The `Interface_Type__c` naming is legacy; it does not require an interface to exist.

Calling the factory directly (`( SRV_RoomReservations ) dfflib.service.newInstance( SRV_RoomReservations.class )`) avoids the static boilerplate but needs a cast at each call site; stay consistent across the codebase.

## Testing

- Services are mockable through `newInstance()`; set mocks with `defineMock`, see [testing-mocking.md](testing-mocking.md).
- Example classes (dfflib-code repo, `code-examples`): `SRV_Request` (HTTP request builder), `SRV_Response` (LWC and HTTP response builder), `SRVo_PostalCodeValidation`, `SRVo_PostalCodeValidationTest`.

## Pitfalls

- Registering the Service in `Dfflib_Service_Config__mdt` is required; an unregistered class does not resolve through the factory.
- Assuming the caller context (user messages, sharing, UoW ownership) breaks caller-agnosticism.

## Migration from fflib

Apply once the D'fflib extensions are installed.

1. Ensure a `Dfflib_Service_Config__mdt` record exists for each Service.
2. Replace `Application.service.newInstance( X.class )` with `dfflib.service.newInstance( X.class )`.

## Site

- https://deloitte-engineering.github.io/dfflib/docs/how/services/
