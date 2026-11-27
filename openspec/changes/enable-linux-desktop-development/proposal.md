# Enable Linux desktop development

## Why

The current workspace runs Ubuntu, but the Flutter project has no Linux runner. Developers cannot launch the app on this host to debug UI and behavior while implementing changes.

## What changes

- Add the standard Flutter Linux desktop runner and build configuration.
- Use the existing SQLite FFI dependency on Linux and Windows, storing the database under the platform application-support directory.
- Document Linux prerequisites and the run, hot-reload, build, and test commands.

## Capabilities

### New capabilities

- `linux-development`: Run and debug Revix as a Linux desktop application with local SQLite persistence.

### Modified capabilities

None.

## Out of scope

- Linux packaging, distribution, signing, or release automation.
- Changes to the product's data model or user-facing behavior.
- Replacing SQLite or adding network services.
