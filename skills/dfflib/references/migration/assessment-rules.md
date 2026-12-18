---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/get-started/, https://deloitte-engineering.github.io/dfflib/docs/how/adoption/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Migration assessment: counting rules

Rules for the migration report's per-layer findings (section 3), baseline (section 2), effort (section 4) and appendix A. The same code gives the same counts on every run.

## Scope
- Scan every Apex class and trigger in the package directories of `sfdx-project.json`.
- Exclude `fflib_*` and `dfflib_*` classes and the Application class(es) recorded in `dfflib.project.md`. The customisation overview (section 1) and the Application -> metadata script cover them.
- Interfaces are not counted as classes. List them on the `Interfaces:` line under the table, each with the layer its implementers take.
- Comments and string literals are not counted.

## Classify each class
First match wins. Main and test classes are counted separately.

| # | Match | Row |
| --- | --- | --- |
| 1 | Trigger handler: named in `triggerHandler( ... )` from a trigger, or extends `BaseHandler`. Trigger files also count here | 5 Triggers |
| 2 | Extends `fflib_SObjectDomain` or `fflib_SObjects`, or implements `fflib_ISObjectDomain` / `fflib_ISObjects`, directly or through a project class or interface | 2 Domain statics |
| 3 | Extends `fflib_SObjectSelector` or implements `fflib_ISObjectSelector`, directly or through a project class or interface | 1 Selectors |
| 4 | Implements `fflib_SObjectUnitOfWork.IDML`, or extends `fflib_SObjectUnitOfWork` | 3 Unit of Work |
| 5 | Schedulable, Batchable, Queueable, `@RestResource`, `@AuraEnabled`, `@InvocableMethod`, `@RemoteAction`, or a VF controller (constructor taking `ApexPages.StandardController` or `ApexPages.StandardSetController`) | 6 Entrypoints |
| 6 | `Service` name suffix, or implements an `I*Service` interface | 7 Logic to Domains/Services |
| 7 | Test utility: name contains `TestFactory`, `TestData`, `TestUtil` or `DataFactory` | 4 Test Factory (test side) |
| 8 | Name prefix recorded in the `dfflib.project.md` Naming table | that layer's row |
| 9 | None of the above | Unclassified |

A test class takes the row of the class it tests: its name without the test suffix from `dfflib.project.md`. A test class whose tested class is not found goes to Unclassified.

## Columns
Each cell is `main / test`.

| Column | Unit | Counts | Applies to rows |
| --- | --- | --- | --- |
| Classes | class | classes classified into the row | all |
| Inline SOQL | statement | `[SELECT ...]`, `Database.query`, `Database.getQueryLocator`, `Database.countQuery` outside row 1 classes | all except 1 |
| Raw query in Selectors | statement | the same statements inside row 1 classes: every query not run through the D'fflib `executeQuery` / `getQueryLocator` / `getCursor` family | 1 |
| Inline DML | statement | `insert`, `update`, `upsert`, `delete`, `undelete`, `merge` and `Database.*` DML calls outside row 3 classes | all except 3 |
| `fflib_*` usages | line | lines with at least one `fflib_` token | all |
| Selectors needing `override` | class | row 1 main classes whose `getSObjectType()` or `getSObjectFieldList()` lacks `override` | 1 (main) |
| `IDML` implementations | class | classes implementing `fflib_SObjectUnitOfWork.IDML` | 3 (main) |
| Hook-based Domains | class | concrete classes that declare or inherit an `on*` override (`onBeforeInsert`, `onValidate`, `onApplyDefaults`, ...) of `fflib_SObjectDomain`; abstract classes are not counted | 2, 5 (main) |
| `WithoutSharing` inner classes | class | inner classes declared `without sharing` | all |

One statement counts once however many lines it spans.

## Cell notation
- `0`: the column applies to the row and nothing was found.
- `n/a`: the column does not apply to the row (see "Applies to rows").
- `-`: no class maps to this side of the row.

## Totals
- Add a `Total` row (sum of every numeric cell; `n/a` and `-` count as 0) and an `Unclassified` row above it.
- Check: Total `Classes` equals the number of classes scanned after exclusions, interfaces excluded.

## Baseline (report section 2)
Derive every measure from the section 3 counts; never classify again.
- Queries in Selectors = Raw query in Selectors / (Raw query in Selectors + Inline SOQL), main and test together.
- Inline DML = the Inline DML total.
- (D')fflib-structured vs legacy classes: classes in rows 1-7 vs Unclassified.

## Effort (report section 4)
Effort per layer by the `Classes` count of its row (main and test together): S = 5 or fewer, M = 6-20, L = more than 20.

## Appendix A
- The top 10 files by their total count, each with its counts per column.
- Line numbers only for a file with 10 or fewer counted items.
- No call-site lists that repeat the section 8 batch plan.
