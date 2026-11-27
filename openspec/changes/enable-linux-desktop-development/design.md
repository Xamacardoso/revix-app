# Design: Linux desktop development

## Platform runner

Generate and retain Flutter's standard `linux/` CMake runner so the target is available to `flutter devices`, `flutter run -d linux`, and `flutter build linux`. Keep generated runner files aligned with the existing Flutter SDK and package identifiers.

## Local database

Linux and Windows use `sqflite_common_ffi`, since the mobile `sqflite` plugin is not available as their native SQLite backend. Initialize FFI before opening the database and place `revix.db` in `<application-support>/revix/`, matching the Windows layout. Android and iOS continue using `sqflite` and its platform database directory.

No schema migration is needed; all targets share the same existing schema and migration functions.

## Developer workflow

Document the Linux toolchain prerequisites and commands for dependency setup, device discovery, debug run, hot reload/hot restart, Linux build, analysis, and tests. The CLI run command is the supported IDE-independent debug entry point; Flutter IDE extensions can attach their normal debugger to the same Linux target.

## Risks

- The host needs Flutter's Linux desktop prerequisites (CMake, Ninja, Clang, GTK development headers, and a working display stack).
- Native SQLite FFI requires a compatible SQLite library/runtime on the host.
- Existing widget tests have known stale dashboard expectations; distinguish those failures from Linux build/startup failures.
