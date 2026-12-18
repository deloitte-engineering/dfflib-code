---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/get-started/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Migrate from fflib to D'fflib

Steps marked "(developer)" are human-only ([hub rule](../../SKILL.md), Human-only steps).

## When
- Adoption path Migrate ([adoption.md](../adoption.md), Adoption path). Fresh -> not this file; Upgrade -> [upgrade.md](upgrade.md).
- D'fflib is backward compatible; adopting its features in existing code is optional and follows the project's timeline.

## Distribution choice
- **D'fflib (full)**: recommended. One unlocked package with `fflib-apex-common`, `fflib-apex-mocks` and all D'fflib extensions. Easy upgrades, no local dependency control.
- **D'fflib BYO**: org-dependent unlocked package with all D'fflib extensions; the project keeps its own fflib classes. Check the prerequisites below before site step 3.
- **Manual**: clone/retrieve the classes from https://github.com/deloitte-engineering/dfflib-code and add them to the codebase; the project owns the release process.
- FAQ "Am I restricted to D'fflib BYO when I have customised fflib?": no. Install the full package and override the fflib classes through the normal deployment process. When deploying only deltas, re-deploy the overridden classes after every D'fflib package update.

### BYO prerequisites (developer)
D'fflib BYO compiles only when installed in the org. The site lists the required fflib classes and signatures: https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#byo-prerequisites. The most recent ones: `fflib_SObjectDescribe.getNameField(Schema.SObjectType)` (fflib-apex-common #539), `fflib_Objects.InvalidValueException` (#536), and the #300 classes (`fflib_IObjects`, `fflib_Objects`, ...; only the subset D'fflib references is mandatory, local `fflib_SObjectDomain` customisations need not be overwritten).
Check that each listed class and signature exists in the project's fflib copy; add what is missing from upstream without overwriting local customisations.

## Site steps
1. **Validate the fflib version (developer).**
   - Determine customisations: check repository history or compare local `fflib_*` classes with upstream (see Customisation overview). Drop customisations that D'fflib features supersede; document the rest. Every future upgrade relies on this overview.
   - BYO only: confirm the project's fflib meets the BYO prerequisites; add missing variables and methods manually.
   - Done when: the customisation overview exists (or "no customisations" is recorded) and BYO prerequisites are met.
2. **Org baseline (developer).** Check that all Apex classes compile and unit tests pass; fix failures or document them.
   - Done when: the baseline result is recorded.
3. **Install the unlocked package (developer)** in a separate or DEV sandbox. Release links: https://github.com/deloitte-engineering/dfflib-code/releases. Options: install for Admins only; compile only the package's classes (`--security-type AdminsOnly --apex-compile package`). Then review [known-issues.md](known-issues.md) and apply the refactorings it lists (for example `override` on all Selectors).
   - Done when: the version shows in Setup -> Installed Packages and known issues are assessed.
4. **Push project-specific overrides (developer, optional).** Retrieve the latest class version from the org, re-apply each customisation and deploy it as an override. Add every customisation to the customisation overview and the deployment process. Consider sharing useful enrichments with the D'fflib maintainers (FAQ "contributing improvements").
   - Done when: each documented customisation is deployed over the package class.
5. **Post-install validation (developer).** Compile all classes and run all unit tests.
   - Done when: results match or beat the site step 2 baseline.
6. **Remove fflib classes from the repository (developer, optional).**
   - Full package: delete the Application class and all `fflib_`-prefixed classes from the repository. Never add them to destructive changes; the package still needs them.
   - BYO: keep the classes in the repository.
   - Done when: regular deployments no longer contain `fflib_*` and the Application class (full package), and no destructive change lists them.
7. **Per-layer migration.** Migrate layers by capacity and priority; see Per-layer migration.
   - Done when: each chosen layer's migration checklist is complete.
8. **Start leveraging.** Apply the patterns per [adoption.md](../adoption.md); installing the package alone does not change code quality.

## Customisation overview
Site step 1 asks for a record of project changes to fflib. Compare each local `fflib_*` class with upstream `fflib-apex-common` (https://github.com/apex-enterprise-patterns/fflib-apex-common) and `fflib-apex-mocks` (https://github.com/apex-enterprise-patterns/fflib-apex-mocks) at the commit the full package includes. v1.0.0 includes apex-common 69ad914 and apex-mocks d81e9e1 (per the v1.0.0 release notes; for other versions read that version's release notes on https://github.com/deloitte-engineering/dfflib-code/releases).

| Class | Reason | Change |
|---|---|---|
| `fflib_Example` | why the project needed it; still relevant? | what differs from upstream |

## Per-layer migration
Order follows [adoption.md](../adoption.md). Each file owns its "Migration from fflib" section; do not duplicate it here.
1. Selectors: [selectors.md](../layers/selectors.md)
2. Domain statics: [domains.md](../layers/domains.md)
3. Unit of Work: [unit-of-work.md](../layers/unit-of-work.md)
4. Test Factory: step 4 of the layer sequence in [adoption.md](../adoption.md)
5. Triggers: [trigger-handlers.md](../layers/trigger-handlers.md)
6. Entrypoints: [entrypoints.md](../layers/entrypoints.md)
7. Business logic: [domains.md](../layers/domains.md), [services.md](../layers/services.md)

Context values for access and sharing modes: [database-context.md](../concepts/database-context.md).

> Doc gap: the Get started migrate step 7 links only Domains, Selectors, Services, Trigger Handlers and Unit of Work, while the Adoption page also sequences Test Factory and Entrypoints. See https://deloitte-engineering.github.io/dfflib/docs/how/get-started/ vs https://deloitte-engineering.github.io/dfflib/docs/how/adoption/.

## Application class to metadata
The page offers an Anonymous Apex script that reads the project's existing Application class factories (`UnitOfWorkFactory`, `SelectorFactory`, `DomainFactory`, `ServiceFactory`) and creates the matching `Dfflib_Domain_Config__mdt`, `Dfflib_Selector_Config__mdt`, `Dfflib_Service_Config__mdt` and `Dfflib_UOW_Config__mdt` records; the alternative is migrating per layer and class. Template: [application-to-metadata.apex](application-to-metadata.apex); fill the placeholders listed in its header with the names the developer confirms. The developer runs it as Anonymous Apex: first with `dryRun = true` and reads the debug log, then with `dryRun = false` to enqueue the deployment. Record types: [metadata-config.md](../concepts/metadata-config.md).

## Site
- https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#migrate-from-fflib
- https://deloitte-engineering.github.io/dfflib/docs/how/get-started/#byo-prerequisites
