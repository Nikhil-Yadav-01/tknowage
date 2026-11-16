# T9A (tknowage) Application Architecture

## 1. Architectural Overview

T9A follows a pragmatic **Feature-First Clean Architecture** powered by **Riverpod** for state management and dependency injection, and a decoupled **AppNavigator** facade backed by **GoRouter**.

```mermaid
flowchart TD
    subgraph FeatureLayer["lib/features/<feature>/"]
        subgraph Presentation["presentation/"]
            Screen["screens/ (Page Widgets)"]
            SubWidgets["widgets/ (Feature Components)"]
            Controllers["providers/ (Notifiers & UI State)"]
        end

        subgraph Domain["domain/"]
            Models["models/ (Pure Dart Entities)"]
            RepoInterfaces["repositories/ (Abstract Interfaces)"]
        end

        subgraph Data["data/"]
            RepoImpl["repositories/ (Concrete / Fake Impl)"]
            DataSources["data_sources/ (API / Local Storage)"]
        end
    end

    subgraph CoreLayer["lib/core/"]
        Nav["navigation/ (AppNavigator Facade)"]
        Theme["theme/ (AppTheme & Colors)"]
        Utils["utils/ (Formatters & Context Exts)"]
    end

    subgraph SharedLayer["lib/shared/"]
        Shells["shells/ (FullPage, Modal, Tab Shells)"]
        CommonWidgets["components/ (Cross-Feature UI)"]
    end

    Screen --> Controllers
    SubWidgets --> Controllers
    Controllers -->|"calls contract"| RepoInterfaces
    RepoImpl -.->|"implements"| RepoInterfaces
    RepoImpl --> DataSources
    RepoImpl -->|"returns"| Models
    Controllers -->|"exposes"| Models
    Screen --> Shells
    Screen --> Nav

    style Presentation fill:#EFF6FF,stroke:#2563EB,stroke-width:2px
    style Domain fill:#F0FDF4,stroke:#16A34A,stroke-width:2px
    style Data fill:#FFFBEB,stroke:#D97706,stroke-width:2px
    style CoreLayer fill:#F8FAFC,stroke:#64748B,stroke-width:2px
    style SharedLayer fill:#FAF5FF,stroke:#9333EA,stroke-width:2px
```

---

## 2. Directory Structure

```text
lib/
├── app/                        # Application entry configuration
│   └── app.dart                # T9AApp (MaterialApp.router)
│
├── core/                       # Global foundation & system utilities
│   ├── constants/              # Asset paths, images, strings, typography constants
│   ├── design/                 # Durations, animations, sizes
│   ├── navigation/             # Unified Navigation & Routing System
│   │   ├── navigation.dart     # Single barrel export
│   │   ├── app_navigator.dart  # Public static facade (AppNavigator.toX / context.nav.toX)
│   │   ├── app_navigation_service.dart # Abstract navigation contract
│   │   ├── go_router_navigation_service.dart # Backing engine implementation
│   │   ├── app_router.dart     # GoRouter configuration & routes
│   │   ├── app_routes.dart     # URL path constants
│   │   ├── route_arguments.dart# Typed route argument containers
│   │   ├── route_guards.dart   # Auth guard blueprint (for future auth phase)
│   │   └── page_transitions.dart # Declarative page transitions
│   ├── theme/                  # Color schemes, ThemeData, dark/light definitions
│   └── utils/                  # Currency formatters, date utilities, context extensions
│
├── shared/                     # Reusable UI across multiple features
│   └── presentation/
│       ├── components/         # Reusable buttons, inputs, headers
│       └── shells/             # AdaptiveNavigationShell, FullPageShell, KycStepShell, ModalShell
│
└── features/                   # Feature-first modules
    ├── address/                # Saved addresses & location confirmation
    ├── auth/                   # Login, OTP verification, Signup
    ├── books/                  # Book details, cart, checkout, my books
    ├── explore/                # Search, categories, filter sheets
    ├── home/                   # Home dashboard, trending, partner cafes
    ├── kyc/                    # KYC status, document selection, Aadhaar, Passport, Selfie
    ├── navigation/             # NavigationScreen (STANDALONE 5-tab shell)
    ├── profile/                # User profile, account actions, dialogs
    ├── rentals/                # Rental history, active rental details, past rental details
    ├── returns/                # Book return flow & drop point selection
    ├── splash/                 # Branded splash screen
    └── wallet/                 # Wallet balance, payouts, bank details, verification
```

---

## 3. Layer Responsibilities

### A. Presentation Layer (`presentation/`)
- **`screens/`**: Top-level page widgets that listen to controllers and render layouts.
- **`widgets/`**: Reusable sub-widgets belonging exclusively to this feature.
- **`providers/`**: Riverpod State Notifiers and Controllers:
  - Hold UI-specific state (`isLoading`, `errorMessage`, `activeFilter`, form values).
  - Provide asynchronous actions (`signIn()`, `confirmReturn()`).
  - Directly invoke domain repository methods.
  - **No business logic in UI widgets**. Widgets call `ref.read(controllerProvider.notifier).action()`.

### B. Domain Layer (`domain/`)
- **`models/`**: Pure Dart data classes.
  - Must be immutable (`final` properties).
  - Provide `copyWith()`, `fromJson()`, `toJson()`, and business-logic getters.
  - **Zero Flutter or Riverpod dependencies**.
- **`repositories/`**: Abstract interfaces defining data contracts.
  - Example: `abstract class BooksRepository { Future<List<Book>> getTrendingBooks(); }`.

### C. Data Layer (`data/`)
- **`data_sources/`**: Low-level communication with remote APIs, local SQLite/Isar storage, or mock JSON.
- **`repositories/`**: Concrete implementations of domain repository interfaces.
  - Example: `BooksRepositoryImpl` or `FakeBooksRepository`.
  - Handle JSON parsing, network error mapping, and local caching.
  - Exposed via a Riverpod provider:
    ```dart
    final booksRepositoryProvider = Provider<BooksRepository>((ref) {
      return BooksRepositoryImpl(ref.watch(apiClientProvider));
    });
    ```

---

## 4. Navigation Architecture

All screen navigation is decoupled from any routing framework via the **`AppNavigator`** facade:

```mermaid
flowchart LR
    Screen["Screen / Widget"] -->|"AppNavigator.toX(context) / context.nav.toX()"| Facade["AppNavigator (Static Facade)"]
    Facade --> Contract["AppNavigationService (Interface)"]
    Contract -.->|"Implemented by"| Engine["GoRouterNavigationService"]
    Engine --> Router["AppRouter.router (GoRouter)"]
```

### Key Principles:
1. **Zero Direct Router Imports in Screens**: Screens never import `go_router` or call `Navigator.of(context)`.
2. **Untouched NavigationScreen**: `lib/features/navigation/presentation/navigation_screen.dart` is registered at `/home` and acts as a standalone shell managing its 5 internal tabs.
3. **Resilient Pop & Fallback**: `AppNavigator.pop` safely pops modal dialogs and bottom sheets via Flutter's `Navigator` before falling back to `GoRouter.pop()`.
4. **Typed Arguments**: Parameters are strictly typed in `lib/core/navigation/route_arguments.dart`.

---

## 5. State Management Standards (Riverpod)

1. **Keep Controllers Simple**: Do not create complex multi-tiered use cases for straightforward CRUD operations. The controller calls the repository directly.
2. **Async Operations with `AsyncValue`**:
   ```dart
   class BookDetailsNotifier extends AutoDisposeAsyncNotifier<BookDetailsState> {
     @override
     FutureOr<BookDetailsState> build() {
       return ref.watch(booksRepositoryProvider).getDetails(bookId);
     }
   }
   ```
3. **UI Consumption**:
   ```dart
   final state = ref.watch(bookDetailsProvider);
   return state.when(
     data: (book) => BookView(book),
     loading: () => const Center(child: CircularProgressIndicator()),
     error: (err, stack) => ErrorDisplay(err),
   );
   ```

---

## 6. Testing Strategy

- **Unit Tests**: Test domain models and data repository implementations using mock/fake data sources.
- **Provider Tests**: Test controllers in isolation using Riverpod's `ProviderContainer`.
- **Widget Tests**: Pump widgets with `tester.pump(duration)` (avoiding `pumpAndSettle` when repeating animations are active in the widget tree).
