# Operational Rules for AI Agents

> [!IMPORTANT]
> **MANDATORY FIRST STEP FOR ANY AGENT IN ANY SESSION**:
> Before planning, generating, or modifying code in this repository, you **MUST ALWAYS** first read:
> 1. [RULES.md](file:///C:/Applications/tknowage/RULES.md) (This file)
> 2. [ARCHITECTURE.md](file:///C:/Applications/tknowage/ARCHITECTURE.md) (Architectural patterns & structure)
> 3. [PLAN.md](file:///C:/Applications/tknowage/PLAN.md) (Project roadmap & current state)

---

## 1. Tool Usage Constraints (Surgical Updates Only)

- **NEVER use full-file overwrite** (`write_file` with `Overwrite=true`) on any existing code file.
- **ALWAYS use the surgical edit tool** (`edit_file`) for all updates to existing files.
- Each edit must be a minimal, precise, targeted patch preserving surrounding code, comments, and formatting.
- `write_file` is strictly reserved for creating **new** files that do not yet exist.

---

## 2. Architecture & Code Structure Rules

- **Feature-First Organization**: Every feature resides in `lib/features/<feature_name>/` and is strictly partitioned into three layers:
  - `presentation/`:
    - `screens/`: Page-level widgets.
    - `widgets/`: Feature-specific sub-widgets.
    - `providers/`: Riverpod Notifiers, AsyncNotifiers, and UI state controllers.
  - `domain/`:
    - `models/`: Pure Dart data entities (`copyWith`, `fromJson`/`toJson`, pure getters). **Zero Flutter/Riverpod dependencies**.
    - `repositories/`: Abstract repository interfaces defining contracts (`abstract class BooksRepository`).
  - `data/`:
    - `data_sources/`: API clients, local storage, or mock JSON data.
    - `repositories/`: Concrete implementations (e.g., `BooksRepositoryImpl`, `FakeBooksRepository`).
- **No Over-Engineering**: Do **NOT** create unnecessary UseCase, Interactor, or redundant Service layers. Providers in `presentation/providers/` directly call domain repository interfaces.
- **Global / Shared Code**:
  - `lib/core/`: System foundation (navigation, theme, formatters, network clients, base failures).
  - `lib/shared/`: Shared layout shells (`FullPageShell`, `AdaptiveNavigationShell`, `ModalShell`) and common UI components used across multiple features.

---

## 3. Navigation System Rules

- **100% Router-Agnostic Screens**: Screens must **never** directly call `Navigator.push`, `Navigator.pop`, `context.push`, or `context.go`.
- **Use `AppNavigator` Facade Exclusively**: All navigation must use `AppNavigator.toX(context, ...)` or `context.nav.toX(...)`.
- **Shell Navigation Standard**: The 5-tab main application shell is managed declaratively via GoRouter's `StatefulShellRoute.indexedStack` in `lib/core/navigation/app_router.dart`, directly wrapping `AdaptiveNavigationShell`. Screens remain 100% decoupled from router internals.
- **Dialogs & Sheets**: Dismiss bottom sheets and dialogs using `AppNavigator.pop(sheetContext, [result])`.
- **Async Results**: Awaiting return values from pushed routes must go through typed `AppNavigator` methods (e.g., `final result = await AppNavigator.toConfirmLocation(context)`).

---

## 4. State Management (Riverpod) Rules

- **Separation of Concerns**: UI widgets only render state and forward user intents. They never perform data transformations or direct network calls.
- **Immutability**: All domain models and UI states must be immutable (`final` fields, `copyWith`).
- **Async Value Handling**: Asynchronous operations in UI must handle all states using `AsyncValue` (`when`, `whenOrNull`, or `guard`).
- **Dependency Injection**: Repositories and external clients are supplied to controllers through Riverpod providers, enabling instant mock swapping in tests.

---

## 5. Quality, Security & Maintenance Standards

- **Code Reusability**: Do not duplicate widgets or utility functions. Extract common UI into `lib/shared/` and utilities into `lib/core/`.
- **Readability**: Keep widgets focused and small (< 200 lines per file). Split complex layouts into dedicated widget files under `widgets/`.
- **Security**: Never hardcode API keys, credentials, or secrets in code. Validate and sanitize user inputs before processing.
- **Zero Static Analysis Issues**: Every change must leave the codebase with **0 errors and 0 warnings** under `dart analyze`.
