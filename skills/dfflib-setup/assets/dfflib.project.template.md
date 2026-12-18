# D'fflib project conventions

- dfflib-version-installed: <x.y.z | none>
- adoption-path: <Fresh | Migrate | Upgrade>
- distribution: <D'fflib | BYO | Manual>
- fflib-customisations: <none | table below>
- application-class: <name(s) | none>
- default-context: <FULL | SHARING_SKIP_PERMISSIONS | NONE | INHERIT>
- team-familiarity: <new | familiar>

## fflib customisations

| Class | Reason | Change |
| --- | --- | --- |

## Layer adoption (site sequence)

| Step | Layer | Status (not started / partial / adopted) |
| --- | --- | --- |
| 1 | Selectors | |
| 2 | Domain statics | |
| 3 | Unit of Work | |
| 4 | Test Factory | |
| 5 | Triggers | |
| 6 | Entrypoints | |
| 7 | Logic to Domains/Services | |

## Naming

| Layer | Prefix | Source (project / site default / site example) |
| --- | --- | --- |
| Domain | | |
| Selector | | |
| Service | | |
| Incoming API Service | | |
| Outgoing API Service | | |
| Entrypoint: Flow | | |
| Entrypoint: Controller | | |
| Entrypoint: Batch | | |
| Entrypoint: Queueable | | |
| Entrypoint: Schedulable | | |

- Test suffix: <Test | _TEST | ...>
- Test data: <D'fflib Test Data Builder | project factory: Name>

## Layer decisions

| Date (Month Year) | Feature or class | Layer | Reason |
| --- | --- | --- | --- |
