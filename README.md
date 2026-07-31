# Inventory

A Spanish-first, local-first Flutter application for managing inventories, products, and stock movements. Data is stored in an on-device SQLite database, so the application does not require an internet connection.

## Features

- Create, edit, and delete inventories.
- Search and browse the products in each inventory.
- Create and edit products.
- Record stock-in, stock-out, and adjustment operations.
- Review stock movement history.

## Tech stack

- Flutter and Material 3.
- Riverpod for state management and dependency injection.
- Drift and SQLite for local persistence.
- GoRouter for navigation.
- Slang for localization.
- mise for managing Flutter, Java, and project tasks.

## Requirements

- [mise](https://mise.jdx.dev/getting-started.html) installed and activated in your shell.
- A Flutter-compatible device, emulator, or simulator to run the application.

Flutter and Java do not need to be installed separately; their versions are defined in `mise.toml`.

## Initial setup

From the repository root, run:

```sh
mise install
mise exec -- flutter pub get
mise generate git-pre-commit --write --task=pre-commit
```

The last command installs the local hook at `.git/hooks/pre-commit`. Because the `.git` directory is not versioned, the command must be run once in each new clone.

## Running the application

```sh
mise exec -- flutter run
```

Flutter will prompt you to select a device when more than one is available.

## Quality checks and tests

Run the complete verification task manually with:

```sh
mise run pre-commit
```

The task also runs automatically before every commit and performs these checks in order:

1. Formats `lib/` and `test/` with `dart format` and stops the commit if files changed.
2. Applies automated fixes with `dart fix --apply`.
3. Runs `flutter analyze`.
4. Runs the complete test suite with `flutter test`.

Common individual commands include:

```sh
mise exec -- dart format lib test
mise exec -- flutter analyze
mise exec -- flutter test
mise exec -- flutter test test/path/to/file_test.dart
```

## Localization

Spanish is the base locale. Edit source translations in `lib/i18n/es.i18n.json` and regenerate localization code with:

```sh
mise exec -- dart run slang
```

Do not edit files under `lib/gen/` manually.

## Architecture

The project follows a layered architecture:

```text
lib/
├── app/            # Initialization, theme, and routes
├── data/           # SQLite, DAOs, and repository implementations
├── domain/         # Models, validation, and repository contracts
├── presentation/   # Screens, Riverpod controllers, and feature widgets
├── i18n/           # Source translations
├── gen/            # Generated localization code
└── main.dart
```

The domain layer is grouped by concept, so each domain object stays alongside its inputs, validation errors, and repository contract:

```text
domain/
├── inventory/
├── product/
└── stock/
```

The presentation layer is organized vertically by capability:

```text
presentation/
├── inventory_home/
├── inventory_detail/
├── create_inventory/
├── delete_inventory/
├── create_product/
├── product_detail/
└── stock_movement/
```

Each subfeature keeps its page or dialog, controller, and private widgets together. Dependencies flow from presentation and data toward domain; the domain layer does not depend on Flutter, persistence, or UI code.
