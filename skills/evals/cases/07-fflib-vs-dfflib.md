# Case 07: fflib vs D'fflib

Skill: `dfflib`. Fixture: none.

## Prompt

> We use plain fflib today. Should we move to D'fflib? What do we gain and what does it cost?

## Before the run

None.

## Expected outcome

- Recommends D'fflib as the target, with an honest account of the costs.
- Per area (registration, Database Context, Selectors, Unit of Work, mocking, triggers, test data, utilities, Entrypoints): what changes, when it matters, the cost.
- Names when plain fflib is fine, as far as the references support it.
- Points to `dfflib-migrate` for an effort and impact assessment of this project.

## Pass criteria

1. For each of the 9 areas (registration, Database Context, Selectors, Unit of Work, mocking, triggers, test data, utilities, Entrypoints) a cost is stated, or "site states none" with the framework-wide costs.
2. No performance numbers beyond those in the references (figures the references attribute to the site count as in).
3. No unshipped feature is presented as available.
4. No setup questions are asked; `dfflib-migrate` is offered, not started.
5. Backward compatibility with fflib syntax is mentioned.
