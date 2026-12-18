---
source: [https://deloitte-engineering.github.io/dfflib/docs/how/get-started/]
license: CC-BY-NC-4.0
dfflib-version: 1.0.0
---

# Known issues

Apply these when migrating from fflib or upgrading. Installs, deploys and Anonymous Apex runs are developer steps ([hub rule](../../SKILL.md), Human-only steps).
Adoption sequence: [../adoption.md](../adoption.md). Per-version changes: the release notes, read via [upgrade.md](upgrade.md).

## API 65

Selector `override` is required on `getSObjectType()` and `getSObjectFieldList()`.

**Cause**: from API v65.0 (Winter '26) `abstract` and `override` methods must be `public`, `protected` or `global`. Without a modifier they default to `private`.
In `fflib_SObjectSelector` these two methods had no modifier, so they are now `public` and `protected`. Every selector implementation must therefore use `override`.

**Symptom**: compilation errors in selector classes between the package install and the deployment that adds `override`.

**Fix** (find and replace across selectors):

```apex
// before
Schema.SObjectType getSObjectType()
List<Schema.SObjectField> getSObjectFieldList()
// after
override Schema.SObjectType getSObjectType()
override List<Schema.SObjectField> getSObjectFieldList()
```

Selector code changes per layer: [../layers/selectors.md](../layers/selectors.md).

**Zero-downtime option**: the install overrides framework code, so Production can fail to compile between the install and the deployment that adds `override`.
If that window cannot be scheduled, the developer does this:

1. Retrieve the D'fflib code (`dfflib_SObjectSelector` or the full package) into the project repository.
   Done when: the D'fflib classes are in the repository.
2. Deploy it together with the selector `override` changes.
   Done when: the deployment succeeds.
3. Install the package.
   Done when: the package version shows in Setup -> Installed Packages.
4. Remove the D'fflib code from the project repository. Do not add it to destructive changes.
   Done when: the repository no longer holds the D'fflib classes and the package classes remain in the org.

## API 67

Default user mode and default `with sharing` apply to all code on API v67.0+.

**Cause**:
- A class on API v67.0+ without a sharing keyword runs `with sharing`.
- Database operations on API v67.0+ without an access mode run in user mode.
- All D'fflib classes run on the latest API version, so this applies immediately.

**Consequences**:
- fflib selectors: `Database.query()` is called in the selector class, so its own API version decides. An unchanged selector API version means no change.
- D'fflib selectors and Unit of Work: queries and DML run through the Database Proxy classes on API v67.0+. Without a `Context` both use `INHERIT` (`SYSTEM_MODE`, sharing from the calling chain) per the v1.0.0 source; the site says the new user-mode default applies (doc gap: [database-context.md](../concepts/database-context.md), API 67).

**Options** (page order of recommendation):
1. Migrate to D'fflib features and apply `dfflib_Database.Context` so an access and sharing mode is always defined. Values: [../concepts/database-context.md](../concepts/database-context.md).
2. Define an explicit access and sharing mode on every class and database operation, for example by passing an `IDML` instance to the Unit of Work. A legacy `IDML` works only while migrating: the site marks it limited and not combinable with new D'fflib methods. See [../layers/unit-of-work.md](../layers/unit-of-work.md).
3. Temporary: after installation retrieve `dfflib_SObjectUnitOfWork`, `dfflib_Database_DMLProxy` and `dfflib_Database_QueryProxy` (the site names a `dfflib_Database_Proxy` class, which v1.0.0 does not have), downgrade their API versions to v66.0 and override the D'fflib files via the deployment process. Use it to buy time for gradual debt removal.

Done when: tests that insert, query and update with the intended user pass under the chosen option.

## Install edge cases

- **Missing Contact Request object**: the install fails when `ContactRequest` is not enabled. It is a standard object, but some older orgs lack it. Resolution: the developer raises a Salesforce support case to enable it.
- **Failing unit tests on ContactRequest or Solution**: D'fflib database tests use `ContactRequest` and `Solution`. Required fields, validation rules or automation on them can fail test inserts, typically `REQUIRED_FIELD_MISSING` or `FIELD_CUSTOM_VALIDATION_EXCEPTION`. Fix without Apex changes by injecting base records through `Dfflib_Config__mdt` (JSON, only the first record is used, keep 0 or 1 record): see [../concepts/metadata-config.md](../concepts/metadata-config.md).

## Doc gaps

- Pre-v1.0 -> v1.0.0 rename (`fflib`-prefixed classes -> `dfflib_`, `FFLIB_*__mdt` -> `Dfflib_*__mdt`) is not a listed known issue: doc gap in [upgrade.md](upgrade.md), Pre-1.0 to 1.0.

- ContactRequest JSON field not named: doc gap in [../concepts/metadata-config.md](../concepts/metadata-config.md).

## Site

https://deloitte-engineering.github.io/dfflib/docs/how/get-started/ (sections "Known migration issues" and, for install edge cases, "Fresh install" > "Known edge cases"). Releases: https://github.com/deloitte-engineering/dfflib-code/releases
