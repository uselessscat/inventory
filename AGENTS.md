# Agents

This repository contains Inventory, a Spanish-first Flutter application for managing inventories, products, and stock movements. It is local-first: application data is stored in a Drift-backed SQLite database on the device.

## Tooling and commands

The project uses `mise` to provide Flutter and Java. Run commands from the repository root and keep the `mise exec --` prefix so the configured toolchain is used.

| Command | Purpose |
|---|---|
| `mise install` | Install the configured Flutter and Java toolchains |
| `mise exec -- flutter pub get` | Install Dart and Flutter dependencies |
| `mise exec -- flutter run` | Run the app on a selected device |
| `mise exec -- flutter analyze` | Run the configured Flutter lints |
| `mise exec -- flutter test` | Run the complete test suite |
| `mise exec -- flutter test test/path/to/file_test.dart` | Run one test file |
| `mise exec -- dart format lib test` | Format Dart source and tests |
| `mise exec -- dart format --output=none --set-exit-if-changed lib test` | Check formatting without changing files |
| `mise exec -- dart run slang` | Regenerate localization code after editing translations |

Before handing off a code change, run formatting, analysis, and the relevant tests. Prefer the full test suite when practical. Report pre-existing failures separately from failures introduced by the change; do not fix unrelated failures without permission.

## Repository map

- `lib/main.dart`: application entry point.
- `lib/app/`: root widget, initialization, theme, and the central GoRouter configuration.
- `lib/domain/inventory/`, `lib/domain/product/`, and `lib/domain/stock/`: domain objects grouped with their inputs, validation exceptions, and abstract repository contracts. This layer must not depend on data or presentation code.
- `lib/data/local/`: declarative Drift tables, generated database code, DAOs, and their Riverpod providers.
- `lib/data/repositories/`: implementations of domain repository contracts and repository providers.
- `lib/presentation/`: UI organized by inventory subfeature. Each folder keeps its page or dialog, Riverpod controller, and private widgets together.
- `lib/i18n/`: source translations. Spanish (`es`) is the base locale.
- `lib/gen/`: Slang-generated localization code; never edit it by hand.
- `test/`: domain, DAO/repository, and widget tests mirroring the production layers.
- `android/`: generated Flutter Android host project. Change it only for Android-specific requirements.

## Architecture rules

Dependencies flow inward: `presentation -> domain` and `data -> domain`. The domain layer owns business concepts and repository interfaces; data implements persistence; presentation coordinates UI state.

- Keep input normalization and validation in domain input objects, following the existing `parse` factory pattern.
- Add persistence operations to a domain repository contract first, then implement them in `lib/data/repositories/` using DAOs.
- Keep SQL, row mapping, soft-delete filtering, and storage details inside `lib/data/local/`.
- Use a repository transaction when one operation must coordinate multiple DAOs atomically.
- Keep widgets focused on rendering and user interaction. Put async mutations in the existing `AsyncNotifier` controllers.
- After a mutation, invalidate every affected Riverpod query provider so visible lists, details, and totals refresh.
- Keep application routes centralized in `lib/app/router.dart`. Pass identifiers through routes rather than passing persistence objects into pages.
- Prefer small reusable widgets under `widgets/` when a page section has independent behavior or test value.

## Database changes

`AppDatabase` defines its schema with Drift `Table` classes in `lib/data/local/tables.dart`. Data access classes use `@DriftAccessor` and Drift's generated Dart query API.

- Keep table and column identifiers in English and use Drift's generated Dart API for schema definitions and queries.
- Never rename or remove persisted columns as incidental cleanup.
- The database is currently resettable during development. Keep `schemaVersion` at `1` and do not add migrations unless explicitly requested; existing local databases must be cleared after schema changes.
- For a schema change, update the declarative table definitions, regenerate Drift output, and add in-memory DAO/repository tests.
- Ask before making a persistent schema change or changing migration strategy.

## State, UI, and localization

- Use Riverpod providers for dependency injection and state. In tests, override repository or database providers rather than introducing global switches.
- Represent loading, data, empty, and error states explicitly. Preserve retry behavior when changing async views.
- Follow Material 3 and the shared theme in `lib/app/theme.dart`; use `material_symbols_icons` for established iconography.
- Do not hardcode user-facing text in widgets. Add Spanish strings to `lib/i18n/es.i18n.json`, use `context.t`, run `mise exec -- dart run slang`, and include the resulting `lib/gen/` updates.
- Preserve accents and natural Spanish wording in UI copy and tests.

## Dart style

- Follow `analysis_options.yaml` and `package:flutter_lints/flutter.yaml`.
- Let `dart format` decide layout; do not hand-align code.
- Use absolute package imports (`/inventory/...`) for project files by default. Relative imports are allowed only when the imported file is in the same directory or a descendant; do not traverse parent directories with `../`.
- Prefer `const` constructors and widgets when values are compile-time constants.
- Use descriptive domain names and named parameters for values that are easy to confuse, especially IDs and quantities.
- Keep nullable values meaningful. Normalize optional free text at the domain boundary instead of scattering trimming and empty-string checks through the UI and data layers.
- Avoid comments that restate code. Document non-obvious business rules, schema compatibility constraints, and surprising provider invalidation behavior.

## Testing conventions

- Add or update tests for behavior changes.
- Put validation tests under the matching domain concept in `test/domain/`.
- Test SQL behavior with `AppDatabase(NativeDatabase.memory())` and close the database with `addTearDown`.
- Use the existing fakes and `pumpInventoryApp` helper for presentation tests. Override providers with the smallest dependency needed by the test.
- Test observable behavior rather than private implementation details. Cover success, validation/error, empty, and refresh behavior when relevant.
- Do not weaken assertions, delete tests, or add broad skips merely to make the suite pass.

## Workflow and boundaries

Always:

- Run `git status --short` before editing and inspect any changed file you will touch.
- Treat all existing changes and untracked files as user work. Preserve them and keep the task diff focused.
- Read the relevant implementation and tests before changing behavior.
- Check the dependency direction and update affected tests and generated localization output.

Ask first:

- Before adding or upgrading dependencies.
- Before changing the database schema or migration strategy.
- Before changing Android platform files, build tooling, CI, signing, deployment, or release configuration.
- Before introducing a new architectural pattern or cross-cutting abstraction.

Never:

- Never discard, overwrite, stage, stash, or rewrite user changes without explicit approval.
- Never commit, push, or open a pull request unless the user asks.
- Never edit generated localization files by hand; change the source translation and regenerate them.
- Never commit secrets, credentials, local databases, build output, `.dart_tool/`, coverage output, or SDK caches.
- Never mix unrelated cleanup or formatting churn into a focused change.
