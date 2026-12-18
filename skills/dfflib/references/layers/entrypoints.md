---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/entrypoints/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Entrypoints

## Responsibilities

An Entrypoint is the class the platform calls: LWC/Aura/Visualforce controllers, Flow and Agent invocables, Batch, Queueable, Schedulable, incoming REST. It validates, delegates, responds.

Method steps, in order:
1. Validate input (mostly for user-triggered entrypoints).
2. Own the transaction: instantiate and commit the Unit of Work here (see [unit-of-work.md](unit-of-work.md)).
3. Delegate business logic to Domains, Selectors and Services.
4. Handle exceptions and register logs.
5. Convert the outcome to a caller-appropriate response (e.g. user-friendly message in the user's language).

Interactions: invoked by the platform only; calls Selectors, Domains, Services, Unit of Work. Layer matrix: [overview.md](overview.md).

## Decision rules

| Type | Annotation / interface |
| --- | --- |
| Agent & Flow actions | `@InvocableMethod` |
| Aura & LWC methods | `@AuraEnabled` |
| Visualforce | standard public class |
| Batch | `Database.Batchable` |
| Queueable | `Queueable` |
| Scheduled | `Schedulable` |

- Prefixes per type: see [../guidelines.md](../guidelines.md), Naming defaults. Incoming REST (`@RestResource`) follows Service naming (`SRVi_`).
- Entrypoints are called by the platform only. The one Apex caller allowed is Scheduled Apex starting a Batch ([overview.md](overview.md), invocation matrix).
- Keep business logic out; delegate to Domains/Services. Centralise reusable logic in a Service, Domain or utility.
- Accept bulk input: `Set<Id>`, `List<Id>` or `List<SObject>`.
- Wrap Domain calls from LWC in a controller class (a Domain is caller-agnostic).
- Take status values and messages from Domains/Services, not hardcoded.
- Pass a Context to Selectors and the Unit of Work: `default-context` from the conventions unless the use case needs another ([../generation.md](../generation.md)); values in [../concepts/database-context.md](../concepts/database-context.md).
- Choose Queueable over `@future`. If `@future` is used, place it in the layer that fits (often Domain or Service); it is not an Entrypoint type and has no prefix.
- Entrypoints need no framework boilerplate: no `newInstance()`, no inherited methods. The skeleton is a project choice.

## API (signatures)

Entrypoints have no D'fflib API; they use platform annotations and interfaces.

| Type | Signature rules |
| --- | --- |
| `@AuraEnabled` | `public static`; class `with sharing`; `cacheable = true` is required for `@wire` but forbids DML; use `cacheable = false` for anything that writes. |
| `@AuraEnabled` params | Use `List<Id>` (not `Set<Id>`), primitives, `Id`, `SObject` lists or `@AuraEnabled` wrappers. Validate: the client is untrusted. |
| `@InvocableMethod` | `static`, one per class, one `List` parameter; output `List` matches input order. Wrapper classes `public`/`global`, fields `@InvocableVariable`. |
| Batch | `start()` returns the Selector query locator; `execute()` owns a UoW per chunk; `finish()` wraps up. |
| Queueable / Schedulable | Constructor args must serialise: pass Ids and simple values. |

## Pattern

Validate -> delegate -> respond, with UoW owned in the method. The site's `SRV_Response` is a project class, not D'fflib.

```apex
@AuraEnabled
public static SRV_Response.Response createReservations( List<RoomReservation__c> reservations ){
    try{
        dfflib_Utils.verifyNotEmpty( reservations, 'reservations' );
        DOM_RoomReservations.newInstance( reservations ).validateRecords();

        dfflib_ISObjectUnitOfWork uow = dfflib.unitOfWork.newInstance( dfflib_Database.Context.FULL );
        uow.registerNew( reservations );
        uow.commitWork();

        return SRV_Response.newInstance()
            .setResponse( SRV_Response.TYPES.CREATED, null )
            .getResponse();
    } catch( Exception ex ){
        return errorResponse( ex );
    }
}
```

`errorResponse( ex )` centralises exception translation: `dfflib_Utils.InvalidInputValueException` -> `INVALID_REQUEST` (message shown as is); `DmlException` -> `DML_ERROR` and `PROCESSING_ERROR` for others, both with a generic user-friendly message; log the exception.

Exception handling per type:
- Controllers: catch, log, return a typed error response.
- Invocable: catch per request, set the error on that row's Response; an uncaught Exception triggers the Flow fault path for the full record set.
- Batch/Queueable: catch and log; do not re-throw (no feedback, aborts chunk/job). Log so the process can be rerun.
- Schedulable: dispatch only (`Database.executeBatch( new Batch_X(), 200 )`), no Domain logic or DML; prefer batch size from a metadata type.

## Testing

Test the single responsibility: other layers are invoked with correct parameters. Test the behaviour of Domains/Services in their own tests. Mock set-up and matchers: [testing-mocking.md](testing-mocking.md).

- Mock every consumed layer (Unit of Work, Domains, Services) with `defineMock`.
- Cover fluent Service stubs, the exception path (verify the `DML_ERROR` response) and partial failure with the recipes in [testing-mocking.md](testing-mocking.md), Stubbing and verifying.
- Verify `registerNew`, `commitWork` once and the response type.

## Pitfalls

- Validate always; the client is untrusted.
- Grant class access (Permission Set/Profile) for Aura/LWC; Visualforce needs it on the page's controller access list.
- Wrap data in `@AuraEnabled` wrapper classes for public front-ends to hide object/field API names; fields without `@AuraEnabled` are not serialised.
- Avoid DML, queries and callouts in loops. Screenflows: one record per call (`requests[ 0 ]`; the Entrypoints page allows it for screenflows only, an exception to the bulkify rule in [../guidelines.md](../guidelines.md), Coding). Autolaunched flows: use a bulk-api Service that owns the UoW.
- Set `callout = true` on the invocable when the Service does callouts.
- Share no UoW across Batch chunks: it cannot be serialised (not usable in `Database.Stateful`). Use `Database.Stateful` only when state must persist.
- Batch scope size sets the transaction size; lower it for heavy Domains or callouts.
- Callouts in Batch/Queueable need `Database.AllowsCallouts`.
- A Scheduled Batch may implement `Database.Batchable<sObject>, Schedulable` in one class.

## Migration from fflib

No mandatory change: Entrypoints inherit nothing. Optionally apply the prefixes, the validate -> delegate -> respond structure, and input validation via `dfflib_Utils`.

## Site

https://deloitte-engineering.github.io/dfflib/docs/how/entrypoints/
