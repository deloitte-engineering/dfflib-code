---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/adoption/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Adoption

Installing the package does not change code quality; apply the patterns gradually. To install or upgrade D'fflib, follow https://deloitte-engineering.github.io/dfflib/docs/how/get-started/ (agent workflows: [migrate](migration/migrate.md), [upgrade](migration/upgrade.md)).

## Adoption path
The single definition the other files point to (site Get started; effort as the site estimates it):

| Path | When | Site effort |
|---|---|---|
| Fresh | no fflib and no D'fflib installed (fresh or existing project) | ~5 min install |
| Migrate | any fflib `apex-common` and/or `apex-mocks` installed, no D'fflib | ~1 day |
| Upgrade | a D'fflib version installed, moving to a later one | ~30 min |

The developer states the installed state (Setup -> Installed Packages); package aliases and code are hints only. Beyond the install, the site estimates applying the patterns ("Application") at ~0-4 months and training the developers ("Adoption") at ~0-2 weeks. Distribution (D'fflib / BYO / Manual): [migrate.md](migration/migrate.md), Distribution choice.

## Axes
- Code adoption axes: team familiarity and org state (fresh vs existing); see Refactoring decision.
- Greenfield with a fully familiar team: enforce the framework from day one. Otherwise adopt gradually.
- Priority: move database interactions (queries, DML) onto (D')fflib first, because mocking in unit tests and shorter deployment times come from that.
- Start with minor adjustments that do not depend heavily on framework signatures; then tighten guidelines and enforcement to the project's code and team experience.
- Keep one approach, including naming conventions, and apply it consistently (see [guidelines](guidelines.md)).

## Layer sequence
Recommended, not the only way. Follow in order:

| Step | Layer | Do |
|---|---|---|
| 1 | Selectors ([selectors](layers/selectors.md)) | Move queries to Selectors: simplest step, easy to track (count inline queries) |
| 2 | Domain statics ([domains](layers/domains.md)) | Move SObject-specific statics (statuses, picklist values) and small SObject utility methods to the Domain to deduplicate |
| 3 | Unit of Work ([unit-of-work](layers/unit-of-work.md)) | Move DML to UoW: enables mocked tests without test data insertion, shorter deployments, simpler relational DML, transaction management, one DML per SObject per transaction |
| 4 | Test Factory ([testing-mocking](layers/testing-mocking.md)) | Move local test data creation to Test Factories for reuse |
| 5 | Triggers ([trigger-handlers](layers/trigger-handlers.md)) | Move each new trigger to the trigger handler, registered in code (page says "metadata-driven"; see Doc gap) |
| 6 | Entrypoints ([entrypoints](layers/entrypoints.md)) | Separate backend initiations (Batch, LWC/Aura/VF controllers, Flows, Queueable) into entry classes with no business logic: they only invoke other layers, manage the transaction, and mutate/translate payloads and texts |
| 7 | Business logic ([domains](layers/domains.md), [services](layers/services.md)) | Move all business logic to Domains or Services by scope |

> Doc gap: step 5 says "metadata-driven trigger handler", but the Trigger Framework page lists metadata-based handler registration as not yet available. See https://deloitte-engineering.github.io/dfflib/docs/how/adoption/ vs https://deloitte-engineering.github.io/dfflib/docs/what/trigger-framework/.

## Refactoring decision
Evaluate in order:
1. Developers familiar with the framework? **No** -> start with statics and queries; apply to all touched and new classes.
2. **Trained/familiar** -> fresh or existing org?
   - **Fresh org** -> apply the framework to ALL code from day one.
   - **Existing org** -> new or existing code?
     - **New code** -> ensure ALL new code applies the framework.
     - **Touching existing code** -> simple or complex?
       - **Simple** -> apply the framework during refactoring; include it in story estimations.
       - **(Too) complex** -> create a Technical Debt user story so a future sprint has time for regression tests.

## Site
- https://deloitte-engineering.github.io/dfflib/docs/how/adoption/
