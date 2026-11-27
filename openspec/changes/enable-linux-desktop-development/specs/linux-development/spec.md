# Linux desktop development

## Requirements

### Requirement: Run Revix on Linux desktop

The application SHALL provide a Linux desktop target that developers can launch and debug with the Flutter toolchain.

#### Scenario: Launch the debug application

- **WHEN** a developer runs `flutter run -d linux` from the project root on a configured Linux desktop host
- **THEN** Flutter builds and launches the Revix application
- **AND** the developer can use Flutter hot reload and hot restart

### Requirement: Persist local data on Linux

The application SHALL use the existing SQLite schema and migrations on Linux, with data stored locally under the application-support directory.

#### Scenario: Open the local database

- **WHEN** the application opens its database on Linux
- **THEN** it initializes the SQLite FFI backend before use
- **AND** opens `<application-support>/revix/revix.db`
- **AND** preserves the existing offline behavior and data model
