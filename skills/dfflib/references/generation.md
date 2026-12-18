---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/adoption/, https://deloitte-engineering.github.io/dfflib/docs/how/guidelines/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Generation rules

Rules for every class the agent writes or refactors, from the hub and from `dfflib-migrate` batches.

## Complete unit

Produce a complete unit per class:

| Part | Rule |
| --- | --- |
| Class | Layer file API and Pattern sections. When the project uses plain fflib: the inline `fflib:` notes and the Migration from fflib section of the layer file |
| Registration | `Dfflib_*_Config__mdt` record for Domains, Selectors and Services, and Unit of Work records for SObjectTypes used by `newInstance()` calls without a `List<SObjectType>` ([metadata-config.md](concepts/metadata-config.md)). fflib: the Application class entry instead |
| Test class | Selector: `mockExecuteQuery()` + `verify*`. Domain, Service, Entrypoint: `defineMock()` for every consumed layer. Trigger Handler: `runHandler()`. Real DML only in `TriggersTest` and integration tests |

## Rules while writing

- **Context**: pass an explicit `dfflib_Database.Context` to every Selector and Unit of Work `newInstance`. Use `default-context` from the conventions unless the use case calls for another value; state why when it deviates.
- **Prefix**: take it from the conventions Naming table. When a layer has no recorded prefix, propose the site default from [guidelines.md](guidelines.md), confirm it with the developer before the first class of that layer, and record it.
- **Familiarity**: `team-familiarity: new` -> apply only Domain statics and Selector queries to the classes being touched or created, explain each choice in one line, and link the site page. `familiar` -> full framework on new code, terse. The developer may switch mode for the conversation.
- **Touched existing code** (Refactoring decision in [adoption.md](adoption.md)): the site gives no criteria for simple or complex, so the developer decides. Simple -> refactor it within the current story and note the estimate impact. Complex -> leave it, and propose a tech-debt note (what, why, risk). Keep every change inside the scope the developer asked for.
- **Test data**: use the test data approach recorded in the conventions (project factory or D'fflib Test Data Builder).
- **Shipped only**: features under "Not yet available" in any reference are described as not yet available and never generated.

Done when: class, registration and test exist; every Selector and Unit of Work instance has a Context; prefixes match the conventions; no "Not yet available" feature is used; conflicts are surfaced.

## Site

- https://deloitte-engineering.github.io/dfflib/docs/how/adoption/
- https://deloitte-engineering.github.io/dfflib/docs/how/guidelines/
