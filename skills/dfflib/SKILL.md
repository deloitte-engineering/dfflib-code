---
name: dfflib
description: "Guides Salesforce Apex work with D'fflib and fflib (Apex Enterprise Patterns). Use when deciding which (D')fflib layer Apex belongs in, writing or refactoring (D')fflib Apex, writing or fixing (D')fflib tests and mocks, planning D'fflib adoption or what to refactor first, using D'fflib collection, validation or picklist helpers, or comparing fflib with D'fflib."
license: CC-BY-NC-4.0 AND BSD-3-Clause (see dfflib/NOTICE)
---

# D'fflib

VERSION: D'fflib 1.0.0 (API 68.0)

Hub of the D'fflib skill set. `dfflib-setup`, `dfflib-migrate` and `dfflib-review` are installed beside this folder and reuse its `references/`.

## 1. Load the project conventions

1. Read `dfflib.project.md` at the repository root when it exists. Its fields are listed in the template of `dfflib-setup` (`assets/dfflib.project.template.md`).
2. When it is missing and the task generates code or migrates code: run `dfflib-setup` first, then continue here. Pure advice questions are answered without setup.
3. Version check, by case:
   - `dfflib-version-installed` is `none`: no check is needed.
   - `dfflib.project.md` is missing: for code generation, review or migration, ask the developer for the installed version, then apply the cases below; for advice-only answers, say the references describe the VERSION line.
   - Installed version above the VERSION line: read the release notes of every later version on https://github.com/deloitte-engineering/dfflib-code/releases and apply their changes on top of the references. Say which versions you read.
   - Installed version below the VERSION line: say the references describe the VERSION line, generate for the installed version only where its release notes allow, and recommend `dfflib-migrate` (Upgrade).

Done when: conventions are loaded, or setup has run, or the task is advice-only and needs none; and any version above the pin is covered by release notes you read.

## 2. Route the task

| Task | Read |
| --- | --- |
| "Where does this belong?" | [layers/overview.md](references/layers/overview.md), then the chosen layer file |
| Write or refactor a class | [generation.md](references/generation.md), the layer file in `references/layers/`, [database-context.md](references/concepts/database-context.md), [metadata-config.md](references/concepts/metadata-config.md), [guidelines.md](references/guidelines.md) |
| Write or fix a test | [testing-mocking.md](references/layers/testing-mocking.md) plus the Testing section of the layer file |
| Collection, validation or picklist helpers | [accelerators.md](references/concepts/accelerators.md) |
| Where to start, what to refactor first | [adoption.md](references/adoption.md) |
| fflib vs D'fflib, "should we move?" | [fflib-vs-dfflib.md](references/fflib-vs-dfflib.md). Answer per area: benefit, cost (site-stated, or "site states none"), when it matters; then offer (do not start) a `dfflib-migrate` assessment. D'fflib keeps fflib syntax working (backward compatible) |
| Migrate from fflib, upgrade D'fflib | Hand over to `dfflib-migrate` |
| Review a diff, branch or files | Hand over to `dfflib-review` |

Layer files: [entrypoints](references/layers/entrypoints.md), [domains](references/layers/domains.md), [selectors](references/layers/selectors.md), [services](references/layers/services.md), [unit-of-work](references/layers/unit-of-work.md), [trigger-handlers](references/layers/trigger-handlers.md).

## 3. Answer a placement question

1. Apply the Placement procedure in `layers/overview.md`.
2. Answer with: the recommended layer and class name (prefix from conventions; without conventions the site default from `guidelines.md`, marked unconfirmed), the reasoning (the invocation-matrix cell or the Domain vs Service row that decides it), and one alternative with the condition under which it wins.
3. Offer to record it under **Layer decisions** in `dfflib.project.md` (columns: Date (Month Year) | Feature or class | Layer | Reason). When the file is missing, show the row and offer `dfflib-setup`.

Done when: the answer names a layer, a reason traceable to the matrix or the Domain vs Service table, and an alternative.

## 4. Generate code

Apply [generation.md](references/generation.md): a complete unit (class, registration, test) per class, and its rules while writing.

Done when: every rule in generation.md is met (its Done when).

## 5. Precedence and conflicts

- Project conventions and project skills win on style, naming, logging and test factories.
- This skill wins on framework API correctness and layer rules.
- On a conflict: state both positions, give your recommendation, and let the developer decide. Offer to record the decision in `dfflib.project.md`.

## 6. Sources and doc gaps

1. Embedded `references/` first.
2. Then the live site: https://deloitte-engineering.github.io/dfflib/llms-full.txt (full content) or the page linked in each reference.
3. `dfflib_` APIs come from these sources only; upstream fflib knowledge covers the inline `fflib:` notes.

A **doc gap** is a contradiction between pages, between docs and release notes, or a missing step (references mark known ones with `> Doc gap:`). When you meet one: state the gap, link both sources, let the developer choose between the readings, and suggest raising it via https://deloitte-engineering.github.io/dfflib/docs/how/support/. Leave the procedure as the sources give it. Where the v1.0.0 source contradicts the site, the reference states the source behaviour and flags the site text as the gap.

## 7. Human-only steps

Package installs, deploys, Anonymous Apex against an org and Setup checks are **human-only**: give the developer the instruction or checklist; the developer runs it and reports back. Commits are the developer's. Every dfflib skill and reference that names a developer step follows this rule.
