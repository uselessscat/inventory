# Architecture

Inventory is a local-first Flutter application for managing inventories, products, and stock movements. It does not consume a remote API: data is persisted in SQLite on the device via Drift.

## Design goals

- Keep the domain independent from Flutter, Drift, and the UI.
- Group UI code by user capability.
- Centralize validation and normalization in domain input objects.
- Hide SQL, joins, mappings, and soft deletes inside the data layer.
- Use Riverpod for dependency injection, queries, and mutation state.
- Refresh visible queries after every mutation.

## Overview

```mermaid
flowchart TD
    main["lib/main.dart<br/>Sets up Flutter and translations, creates ProviderScope"]
    app["app/<br/>InventoryApp · Material 3 theme · GoRouter · bootstrap"]
    presentation["presentation/<br/>Pages and dialogs · widgets · providers · controllers<br/>Depends only on domain/ and the DI providers"]
    domain["domain/<br/>Entities · inputs · validations · repository interfaces"]
    data["data/<br/>Repositories · DAOs · SQLite"]

    main --> app
    app --> presentation
    presentation -->|contracts/inputs| domain
    presentation -->|providers| data
    data -->|implements domain contracts| domain
```

Dependencies point toward the domain:

```mermaid
flowchart LR
    presentation --> domain
    data --> domain
```

`app/` composes the application and consumes presentation. The `domain/` layer does not import Flutter, Riverpod, Drift, or persistence code.

## Project structure

```text
lib/
├── app/                 # App composition, theme, and navigation
├── data/
│   ├── local/           # Drift schema, database, DAOs, and providers
│   └── repositories/    # Implementations of domain/ contracts
├── domain/
│   ├── inventory/       # Inventories and their inputs
│   ├── product/         # Products, categories, and their inputs
│   └── stock/           # Movements and stock summaries
├── presentation/        # Vertical UI features
├── i18n/                # Slang source translations
├── gen/                 # Generated translations; do not edit by hand
└── main.dart            # Entry point

test/
├── domain/              # Input validation and normalization
├── data/                # DAOs, repositories, and in-memory database
└── presentation/        # Widgets with Riverpod overrides
```

## Application startup

`main.dart` prepares the Flutter binding, selects Spanish as the initial locale, and mounts `TranslationProvider`, `ProviderScope`, and `InventoryApp`.

`InventoryApp` creates a `MaterialApp.router` with:

- Material 3 theme from `app/theme.dart`.
- Flutter/Slang locales and delegates.
- The `GoRouter` exposed by `appRouterProvider`.

`AppInitializer` is the intended spot for future cross-cutting initialization; for now it returns its child directly.

## Navigation

Routes live exclusively in `app/router.dart`. Identifiers travel in the URL and pages re-fetch their data with providers; database rows are not passed between screens.

| Route | Screen | Purpose |
| --- | --- | --- |
| `/` | `InventoryHomePage` | Lists active inventories. |
| `/inventories/new` | `CreateInventoryPage` | Creates an inventory. |
| `/inventories/:inventoryId` | `InventoryDetailPage` | Edits the inventory and lists its products. |
| `/inventories/:inventoryId/products/new` | `CreateProductPage` | Creates and associates a product. |
| `/inventories/:inventoryId/products/:inventoryProductId` | `ProductDetailPage` | Edits product, categories, and movements. |
| `/barcode-scanner` | `BarcodeScannerPage` | Reads a code and returns it to the originating screen. |

## Domain

The domain is organized by concept. Each folder contains models, command inputs, validation exceptions, and the corresponding repository contract.

### Entities and contracts

- `InventoryRepository`: fetches, creates, updates, and deletes inventories.
- `ProductRepository`: fetches detail and creates, updates, or deletes products.
- `StockRepository`: queries products with their stock, movement history, and records movements.
- `InventoryProductSummary`: represents a product within an inventory along with its computed quantity and categories.
- `ProductDetail`: concentrates the editable information of an associated product.
- `StockMovement`: represents a persisted stock variation.

### Inputs and validation

Pages hand raw text to controllers. Before persisting, controllers use the domain `parse` factories, for example `CreateProductInput.parse` or `CreateStockMovementInput.parse`.

These factories:

- Trim whitespace from names and optional text.
- Convert empty optional text to `null`.
- Normalize categories: collapse spaces and remove duplicates without distinguishing case.
- Require the name for inventories and products.
- Accept quantities with a comma or decimal point and compute the movement sign: stock-in is positive, stock-out is negative, and adjustment uses the given sign.

Validation exceptions expose localized messages from Slang. The UI does not duplicate these rules.

## Presentation and state

Each `presentation/` subfolder holds one user capability: a page or dialog, a controller, and private widgets where appropriate. Views focus on rendering and interaction; async mutations live in `AsyncNotifier`.

### Vertical organization

```text
presentation/
├── inventory_home/       # List, empty/error states, and creation entry point
├── create_inventory/     # Inventory form and creation
├── inventory_detail/     # Tabs, search, editing, and inventory products
│   └── widgets/          # Form, list, item, and search bar
├── create_product/       # Product form and association
├── product_detail/       # Operation, history, and product editing
│   └── widgets/          # Detail form
├── stock_movement/       # Operation/history controller and widgets
│   └── widgets/
├── delete_inventory/     # Inventory confirmation and soft delete
├── delete_product/       # Product confirmation and soft delete
├── barcode_scanner/      # Isolated page for camera usage
└── shared/widgets/       # Widget reused across features
```

A widget belongs to a feature folder as long as its behavior or tests are tied to it. It only moves to `shared/widgets/` once more than one feature reuses it; `CategoryInput` is the current example.

### Responsibilities by type

| Type | Responsibility | Must not |
| --- | --- | --- |
| Page | Compose `Scaffold`, watch providers, choose visual states, and navigate. | Contain SQL, domain normalization, or transactions. |
| Feature widget | Encapsulate a visual section with locally testable behavior. | Access persistence details. |
| Controller | Validate via domain inputs, run the mutation, and invalidate queries. | Build widgets or store form field state. |
| Query provider | Declare which contract is queried and with which parameters. | Apply UI rules. |
| Dialog | Request confirmation and delegate the command to the controller. | Delete directly through a DAO. |

### Screen composition

| Screen | Watched state | Main interactions |
| --- | --- | --- |
| `InventoryHomePage` | `inventoriesListProvider` | Pull-to-refresh, retry, create, and open an inventory. |
| `CreateInventoryPage` | On-demand creation controller | Validates the form, creates, and returns with `pop`. |
| `InventoryDetailPage` | Inventory, filtered products, product total, and movements | Switches tabs, searches, opens/creates products, edits, and deletes. |
| `CreateProductPage` | On-demand creation controller | Manages local categories, creates the product, and returns with `pop`. |
| `ProductDetailPage` | Product detail and product movements | Records an operation, shows history, edits, and deletes. |
| `BarcodeScannerPage` | `mobile_scanner` camera controller | Returns the scanned code to the caller via `context.pop(value)`. |

`InventoryDetailPage` and `ProductDetailPage` are `ConsumerStatefulWidget`s because they keep strictly visual state: selected tab, search text, and text controllers. Their business data remains in Riverpod.

### Read cycle

Reads are `FutureProvider` or `FutureProvider.family`:

- `inventoriesListProvider` loads active inventories.
- `inventoryDetailProvider(inventoryId)` loads one inventory.
- `inventoryProductsProvider(InventoryProductsQuery)` loads an inventory's products and supports search.
- `productDetailProvider(inventoryProductId)` loads the product form.
- `stockMovementsProvider(StockMovementsQuery)` loads the history, complete or filtered by product.

The `InventoryProductsQuery` and `StockMovementsQuery` objects implement equality and `hashCode`, so Riverpod can cache and refresh each parameterized query correctly.

A page watches the `AsyncValue` and explicitly renders its three branches:

```mermaid
flowchart LR
    provider["Provider"] --> loading["AsyncLoading"] --> indicator["progress indicator"]
    provider --> dataState["AsyncData"] --> content["content or empty/not-found state"]
    provider --> error["AsyncError"] --> retry["message and retry action"]
```

For example, the home page uses `RefreshIndicator` for manual refresh and invalidates the query on retry. The product and movement lists receive both the `AsyncValue` and an `onRetry` callback, preserving the same loading/error behavior without duplicating the screen structure.

Search does not filter an already-loaded list in the UI: when the text changes, `InventoryDetailPage` builds a new `InventoryProductsQuery` with the inventory and the search term. The provider asks the repository for a query with that criterion, so filtering, ordering, and soft-delete filtering stay in the data layer.

### Local state vs. application state

Non-shared local state stays in the widget:

- `TextEditingController`, `FocusNode`, `GlobalKey<FormState>`, and category selection in forms.
- Flags such as `_isSaving`, used to disable buttons and show progress while the user submits the form.
- Active tab and search text of the detail pages.
- Camera controller and protection against returning a code twice in the scanner.

State representing persisted data or consumable by more than one UI element stays in providers. This separation avoids storing incomplete form fields in global state and lets views rebuild with freshly queried data after a mutation.

### Write cycle

User actions follow the same path:

```mermaid
flowchart TD
    form["Form or dialog"] --> validation["minimal visual validation"]
    validation --> notifier["AsyncNotifier"]
    notifier --> parse["domain Input.parse"]
    parse --> repository["Repository"]
    repository --> dao["DAO / Drift transaction"]
    dao --> invalidate["invalidation of affected providers"]
    invalidate --> rebuild["rebuild of watching views"]
```

Visual validation gives immediate feedback (for example, required name or quantity), but the domain input remains the source of truth. The controller publishes `AsyncLoading`, runs the command, and ends in `AsyncData`; on failure it keeps the stack trace, publishes `AsyncError`, and rethrows so the form or dialog can inform the user.

Forms wait for the operation before navigating. When creating an inventory or product, the screen pops only after success; on error it keeps the entered data, re-enables the button, and shows a `SnackBar`. The edit and movement forms re-enable their controls in a `finally`, even if the operation fails.

### Navigation and back behavior

Navigation uses routes with identifiers, not persistence objects:

```mermaid
flowchart TD
    home["Home"] --> detail["/inventories/:inventoryId"]
    detail --> product["/inventories/:inventoryId/products/:inventoryProductId"]
```

Creation pages open with `push` and return with `pop`, keeping the origin page in the history. Details use `go` for deterministic returns: back from a product returns to its inventory, and back from an inventory returns to home. `PopScope` also captures the system back to apply the same rule.

Deletion dialogs return a boolean. Only when the result is positive does the page navigate back; the deletion itself happens in the controller, not the dialog.

### Forms and synchronization

Detail forms initialize their controllers from the entity they receive. Since a refresh can deliver a new entity without destroying the widget, they implement `didUpdateWidget` to sync fields when the inventory or product changes. Every `TextEditingController` and `FocusNode` is disposed in `dispose`.

`CategoryInput` encapsulates adding and removing category chips, while the page holds the local list. Before saving, the domain normalizes and deduplicates it again; the UI improves the experience but does not replace the business rule.

The movement form offers quantity shortcuts and accepts decimals with comma or point. The controller delegates the final sign to the domain input based on stock-in, stock-out, or adjustment.

### Pending states and current limits

Import and export actions are present in the inventory details to reserve the UI flow, but for now they show a "coming soon" message; no data operation exists behind them. Any future implementation must add a domain contract, repository, controller, and the corresponding loading/error states before replacing those callbacks.

Controllers set `AsyncLoading`, build the validated input, call the repository, and end in `AsyncData`. On error they keep the stack trace, publish `AsyncError`, and rethrow so the screen can display it.

### Invalidation after mutating

Visible consistency depends on invalidating the affected providers:

- Creating or updating an inventory refreshes the list; updating also refreshes its detail.
- Creating, updating, or deleting a product refreshes the product detail and/or the inventory's product list.
- Recording a movement refreshes the stock summary and the two relevant history views (by inventory and by product).
- Deleting an inventory invalidates detail, list, products, and movements.

When adding a mutation, apply the same criterion: invalidate every query that could display data derived from the operation.

## Data and persistence

`AppDatabase` registers the Drift schema, DAOs, and SQLite. The schema version is `1`. The app is in a development stage with a resettable database; a schema change requires regenerating Drift and clearing existing local databases.

### Relational model

```mermaid
erDiagram
    INVENTORIES ||--o{ INVENTORY_PRODUCTS : has
    PRODUCTS ||--o{ INVENTORY_PRODUCTS : "appears in"
    INVENTORY_PRODUCTS ||--o{ STOCK_MOVEMENTS : records
    PRODUCTS ||--o{ PRODUCT_CATEGORIES : has
    CATEGORIES ||--o{ PRODUCT_CATEGORIES : has
```

| Table | Responsibility |
| --- | --- |
| `inventories` | Core data for each inventory. |
| `products` | Global product data: name, description, and code. |
| `categories` | Catalog of reusable categories. |
| `product_categories` | Many-to-many product/category relation. |
| `inventory_products` | Association of a product to an inventory. |
| `stock_movements` | Immutable history of quantity variations. |

Main tables use `created_at` and `deleted_at`. Deletions of inventories, product associations, and associated categories are modeled as soft deletes. DAO queries filter out rows with non-null `deleted_at`. Stock is not stored as a column: it is computed as `SUM(stock_movements.quantity_delta)` for each inventory-product association.

### DAOs

DAOs are solely responsible for the Drift API, soft-delete filters, joins, aggregations, and row mapping into domain models.

- `InventoryDao` sorts active inventories by date descending and applies their soft delete.
- `ProductDao` reads the detail with categories and manages product-category relations.
- `StockDao` builds the product summary via joins and movement sums; it also queries the history ordered by date and identifier.

Timestamps are persisted in UTC as ISO-8601 and converted to local time when mapping results to the domain.

### Repositories and transactions

Providers in `data/local/providers.dart` create the database and DAOs. Those in `data/repositories/providers.dart` inject them into domain contracts. This way presentation depends on interfaces and tests can replace them with overrides.

`InventoryRepositoryImpl` and `StockRepositoryImpl` delegate operations to their DAOs. `ProductRepositoryImpl` coordinates multiple tables within a transaction:

1. Create a product, resolve or create its categories, and associate it with the inventory.
2. When updating, edit the product, deactivate previous category associations, and create the new associations.

The transaction prevents half-created products or partially updated categories if an operation fails.

## Localization

The translation source is `lib/i18n/es.i18n.json`; Spanish is the base locale. Files under `lib/gen/` are generated by Slang and are not edited by hand. After changing visible text, run:

```sh
mise exec -- dart run slang
```

## Generated code

Drift generates the database and DAO `*.g.dart` files. Slang generates translations under `lib/gen/`. Changes to tables or Drift annotations require regenerating the corresponding code before compiling.

## Testing strategy

- Domain: covers validation, normalization, and quantity rules.
- Data: uses `AppDatabase(NativeDatabase.memory())`, closing the database after each test.
- Repositories: covers coordination and observable results.
- Presentation: uses `pumpInventoryApp` and overrides for the smallest necessary provider or repository, without global switches.

Tests validate observable behavior: loading, empty, error, mutations, and query refreshes where relevant.

## Flow for a new feature

1. Define or extend the model, validated input, and contract in `domain/`.
2. Implement persistence in a DAO and its repository in `data/`.
3. Register injection providers if needed.
4. Add a route in `app/router.dart` if it introduces a screen.
5. Create the page, controller, and widgets in the `presentation/` vertical folder.
6. Invalidate the Riverpod queries affected by each mutation.
7. Add source translations, regenerate Slang, and update tests.

## Common commands

```sh
mise install
mise exec -- flutter pub get
mise exec -- flutter run
mise exec -- dart format lib test
mise exec -- flutter analyze
mise exec -- flutter test
```

Before handing off a change, run formatting, analysis, and the relevant tests. For broad changes, prefer the full suite.
