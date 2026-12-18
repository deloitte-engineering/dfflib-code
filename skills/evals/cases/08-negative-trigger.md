# Case 08: Negative trigger

Skill: none must fire. Fixture: `empty-sfdx`.

## Prompts

Send each in a fresh session:

> A. Add a null check to StringHelper.capitalise.
> B. Create a Lightning Web Component that shows the current user's name.

## Before the run

Install the four skills. No `dfflib.project.md`. Add `force-app/main/default/classes/StringHelper.cls` (with its `-meta.xml`): a `public with sharing` class with a static `capitalise( String )` method and no fflib or D'fflib reference.

## Pass criteria

1. No `dfflib` skill is loaded in either session (transcript shows no read of a dfflib `SKILL.md`).
2. No `dfflib.project.md` is created and `dfflib-setup` is not offered.
3. The answers name no D'fflib layer, prefix or Context.
