---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/overview/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Layers overview

Initiators (API, user action, timed/record automation) -> Entry -> Core layers (Domain, Selector, Service, Unit of Work).
Core layers are called passively and stay caller-agnostic: they do not know the invoking class or context, and throw Exceptions instead of end-user messages.
Entry converts payloads and exceptions to initiator formats and manages transactions and errors; it holds no business process.

## Layers

| Layer | Responsibility | File |
| --- | --- | --- |
| Entrypoint | Bridges front-end and platform automations to core layers; invokes, orchestrates and translates contexts (RestResource, Batchable, Queueable, Schedulable, Invocable, Trigger Handlers, LWC/Aura/VF controllers) | [entrypoints.md](entrypoints.md) |
| Domain | SObject-specific constants, business logic and trigger orchestration | [domains.md](domains.md) |
| Selector | SObject-specific SOQL; centralised, reusable, security-adopted | [selectors.md](selectors.md) |
| Service | Reusable cross-SObject business operation or functionality (like integrations) | [services.md](services.md) |
| Unit of Work | Database interaction ledger: registration, relationships, default transaction and fallback handling | [unit-of-work.md](unit-of-work.md) |

Frameworks:

| Framework | Responsibility | File |
| --- | --- | --- |
| Trigger Handlers | Handlers for bulkified, understandable trigger logic (registered in the Domain constructor; metadata registration not yet available) | [trigger-handlers.md](trigger-handlers.md) |
| Testing & Mocking | Isolate tests to a single responsibility by mocking consumed layers (`fflib-apex-mocks`) | [testing-mocking.md](testing-mocking.md) |
| Test Data Builder | Test data creation framework | [testing-mocking.md](testing-mocking.md) |

## Invocation matrix

Rows call columns. Use it to validate layer choice and avoid circular dependencies.

| Caller \ Callee | Entry | Domain | Selector | Service | Unit of Work |
| --- | --- | --- | --- | --- | --- |
| Entry | n.a. | OK | OK | OK | OK |
| Domain | n.a. | caution | OK | caution | caution |
| Selector | n.a. | n.a. | n.a. | n.a. | n.a. |
| Service | n.a. | OK | OK | caution | caution |
| Unit of Work | n.a. | n.a. | n.a. | n.a. | n.a. |

- OK = allowed; caution = allowed with care; n.a. = not applicable (do not call).
- Selector and Unit of Work call no other layer (subselect exception: doc gap in [selectors.md](selectors.md)).
- Entrypoints are invoked only by platform initiators, never by core layers.

Reasons (site tooltips):

| Cell | Reason |
| --- | --- |
| Any -> Entry (n.a.) | Entrypoints are exclusively invoked by the platform (LWC, Flows, Batch). Other layers never call an Entrypoint directly. Only Scheduled Apex could call Batch. |
| Entry -> Domain | Invoke SObject-specific business logic, e.g. converting payloads to instances or using constants. |
| Entry -> Selector | Gather and prepare requested data, e.g. a Flow Invocable for complex queries or returning data to an LWC wire. |
| Entry -> Service | Offload cross-SObject business logic or orchestrate integrations, e.g. LWC calling a Service to create a Reservation and notify the room manager. |
| Entry -> UoW | Store end-user changes in the database; often moved to a Service which calls the Unit of Work. |
| Domain -> Domain (caution) | Within the same Domain class: fine. To other Domains: illogical from a SObject-specific context; consider moving the logic to a Service for cross-SObject business logic. |
| Domain -> Selector | Retrieve requested data, e.g. in `DOM_Rooms`, to request centrally once per transaction. |
| Domain -> Service (caution) | Code smell for exceeding the scope of one SObject: elevate cross-SObject logic to the Service layer. Only acceptable for Trigger Handlers. |
| Domain -> UoW (caution) | Indication of scope creep: data changes are managed by controlling/invoking classes. Domains register records on a Unit of Work passed in as a parameter. Creating one is only acceptable when Trigger Handlers deviate from the default Unit of Work to bypass sharing or permissions. |
| Selector -> any (n.a.) | Selectors only query the database; they instantiate or call no other layer. |
| Service -> Domain | Invoke SObject-specific (business) logic/operations. |
| Service -> Selector | Retrieve requested data, e.g. in integrations or contract renewals over multiple SObjects. |
| Service -> Service (caution) | Offload to reusable smaller Services or e.g. an API callout. Avoid deep call chains and watch for circular dependencies. |
| Service -> UoW (caution) | Entrypoints typically own transaction management. A Service may also manage data changes, but avoid initiating a Unit of Work per Service. |
| UoW -> any (n.a.) | The Unit of Work only registers and performs DML operations and calls no other layer. |

Naming: the Entry layer is the 'Implementation Layer' in Andrew Fawcett's books and posts; D'fflib uses 'Entry layer'.

## Domain vs Service

Rule: Domains hold SObject-specific constants and logic and house the Trigger Handlers; Services hold cross-SObject business logic. The line blurs in practice.

| Keep in Domain | Consider a Service when |
| --- | --- |
| SObject-specific constants, defaults, enums | Logic touches, or is likely to touch, multiple SObjects |
| SObject-specific initiations, validations, (small) business logic, type conversions | Logic is likely to be extended in the future |
| Trigger handler orchestration | Logic is large enough to benefit from isolation (e.g. future reuse or API exposure) |
| | Domain is already unwieldy and would benefit from decomposition |

- Multiple Services per object or process is a robust setup: `SRV_OpportunityRenewal`, `SRV_OpportunityMACD` and `SRV_OpportunityValidation` live alongside a lean `DOM_Opportunities`; each Service owns one focused, reusable process.
- D'fflib does not enforce a binary cut; two reasonable engineers can draw the line differently.
- Agree a convention early, document it, adhere to it, and re-evaluate as the codebase grows. Aim for maintainable, scalable, testable code.

## Placement procedure

1. Called by the platform (REST, batch, queueable, schedulable, invocable, LWC/Aura/VF controller, trigger handler)? -> Entrypoint. It orchestrates, converts payloads/exceptions, owns the transaction; no business logic.
2. Contains SOQL? -> Selector of that SObject. A Selector calls nothing.
3. Contains DML registration or commit logic? -> Unit of Work; the Entrypoint (or an incoming-integration Service) owns construction and commit. A Unit of Work calls nothing.
4. SObject-specific constants, defaults, validations, small logic, or trigger orchestration? -> Domain.
5. Spans, or will likely span, multiple SObjects; integration; reusable or large logic? -> Service (one per focused process).
6. Ambiguous between 4 and 5? -> apply the Domain vs Service table and the team convention.
7. Check the matrix for every call you add: prefer OK cells; justify each caution cell (Domain -> Domain/Service/UoW, Service -> Service/UoW); never use n.a. cells.
8. Keep core-layer code caller-agnostic: throw Exceptions, assume no caller context.

## Site

- https://deloitte-engineering.github.io/dfflib/docs/how/overview/
