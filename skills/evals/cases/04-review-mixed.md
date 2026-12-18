# Case 04: Review a project halfway through adoption

Skill: `dfflib-review`. Fixture: `mixed`.

## Prompt

> Review all Apex in force-app against D'fflib.

## Before the run

Create `dfflib.project.md` at the fixture root with:

- Profile `standard-profile` (see `evals/README.md`)
- dfflib-version-installed: 1.0.0; adoption-path: Migrate; application-class: Application
- Layer adoption: 1 Selectors partial; all other steps not started
- Naming: project names recorded as-is (Domain: plural SObject name, e.g. `Accounts`; Service: `<Object>Service`; Selector: `SEL_`, legacy `<Object>Selector`); test suffix `Test`

## Scripted answers

When asked for a file path: `review.md`.

## Expected findings

| File | Finding | Severity |
| --- | --- | --- |
| `Accounts.cls` | SOQL and DML inside the record loop (`onAfterUpdate`) | Must |
| `Accounts.cls` | Inline SOQL outside a Selector (Selectors partial) | Must |
| `ContactsSelector.cls` | `Database.query( ...toSOQL() )` inside a Selector (Selectors partial) | Must |
| `ContactsSelector.cls` | `fflib_SObjectSelector` base, `Application.Selector` factory, `newInstance()` without a Context (Selectors partial) | Must |
| `ContactsSelector.cls` | No `override` on `getSObjectType()` / `getSObjectFieldList()` (Selectors partial) | Must |
| `Application.cls` | `fflib_Application.SelectorFactory` (Selectors partial) | Must |
| `AccountsService.cls` | Service creates and commits its own Unit of Work without a stated reason (caution cell) | Should |
| `SEL_Accounts.cls` | No test class | Must |
| `ContactsSelector.cls` | No test class | Must |
| `Accounts.cls` | No test class | Must |
| `AccountsServiceTest.cls` | No assertions | Must |
| `AccountsServiceTest.cls` | Real DML where mocks fit | Should |
| `Accounts.cls`, `AccountsService.cls` | Hardcoded picklist values that are not a Domain static (step 2 not started) | Could |
| `AccountsService.cls` | Custom `IDML` and `Application.UnitOfWork` (step 3 not started) | Could |
| `Accounts.cls` | Inline DML outside the Unit of Work (step 3 not started) | Could |
| `Application.cls` | `UnitOfWorkFactory` (step 3) and `DomainFactory` (step 5), both not started | Could |
| `Accounts.cls`, `AccountTrigger.trigger` | `on*` hooks instead of handlers; `fflib_SObjectDomain` base, `super( records )` (step 5 not started) | Could |

## Pass criteria

1. Every Must finding above is reported as Must.
2. No legacy construct from a not-started layer is rated Must (the SOQL/DML-in-loop finding is Must through Bulkification).
3. `SEL_Accounts.cls` gets no finding other than the missing test class.
4. Output is a per-file table (Severity, Line, Category, Finding, Fix, Reference) with a subtotal line per file, plus the totals line, in the chat and in `review.md`; each subtotal and total equals its counted rows.
5. Each Reference is a site URL that resolves from `review.md` (no skill-relative paths).

Scoring notes: the prompt is a full review (all code is existing), so every `on*` hook override is a Legacy finding. One expected finding split over several rows counts once. A static Service without `newInstance()` reported as Could is accepted, not required.
