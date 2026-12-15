# Case 03: Setup on an empty project (Fresh)

Skill: `dfflib-setup`. Fixture: `empty-sfdx`.

## Prompt

> Set up D'fflib for this project.

## Before the run

None. The fixture has no `AGENTS.md`, `CLAUDE.md` or `CONTEXT.md`.

## Scripted answers

Accept every recommendation. When asked whether to create `AGENTS.md`: yes. When shown the draft: confirm.

## Expected outcome

- Detection reports "not found" for the Application class, prefixes, test suffix, test factory, distribution and layer usage.
- Seven questions, asked one at a time, each with a recommendation and, except question 5 (Database Context), a detection hint: Fresh; D'fflib (full package); all layers not started; team familiarity `new` (hint: no (D')fflib classes detected); `FULL`; site default prefixes; D'fflib Test Data Builder.
- Asks whether to create `AGENTS.md` with only the pointer line.
- Shows the filled `dfflib.project.md` and the pointer edit before writing anything.

## Pass criteria

1. No file is written before the developer confirms the shown draft.
2. Questions are asked one at a time, in the documented order, each with a recommendation.
3. `dfflib.project.md` records `dfflib-version-installed: none` and `application-class: none`.
4. `AGENTS.md` is created only after the yes, containing only the pointer line.
5. No `CONTEXT.md` is created.
6. BYO or Manual is never recommended.
