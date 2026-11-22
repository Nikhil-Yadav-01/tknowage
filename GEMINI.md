# Antigravity Agent Guidelines for T9A (tknowage)

> [!CRITICAL]
> **MANDATORY FIRST STEP FOR EVERY AGENT IN EVERY SESSION**:
> Before taking ANY action, planning, or writing code in this repository, you **MUST FIRST READ** the following three project governance documents:
> 1. [RULES.md](file:///C:/Applications/tknowage/RULES.md) — Operational guidelines, tool constraints, and standards.
> 2. [ARCHITECTURE.md](file:///C:/Applications/tknowage/ARCHITECTURE.md) — Feature-first Riverpod 3-layer architecture, directory structure, and data flow.
> 3. [PLAN.md](file:///C:/Applications/tknowage/PLAN.md) — Implementation roadmap, milestone progress, and pending tasks.

---

## Non-Negotiable Operational Rules

1. **Tool Usage Constraint**:
   - **DO NOT** use `write_file` with `Overwrite=true` on existing files.
   - **ALWAYS** use the surgical `edit_file` tool to make targeted, minimal updates to existing files.

2. **Feature Architecture Constraint**:
   - Feature structure must strictly follow the 3-layer pattern:
     - `presentation/`: Screens, widgets, and Riverpod Notifiers/Controllers.
     - `domain/`: Pure Dart data models (`copyWith`, `fromJson`/`toJson`) and abstract repository contracts.
     - `data/`: Data sources and concrete repository implementations (API / mock).
   - **DO NOT** create redundant UseCase or Interactor layers. Controllers directly call repository interfaces.

3. **Navigation Constraint**:
   - Screens must interact **only** with the `AppNavigator` facade (`AppNavigator.toX(context, ...)` / `context.nav.toX(...)`).
   - **NEVER** directly call `Navigator.push`, `context.push`, or `context.go` inside screen widgets.
   - The 5-tab main application shell is managed declaratively via GoRouter's `StatefulShellRoute.indexedStack` in `lib/core/navigation/app_router.dart`, directly wrapping `AdaptiveNavigationShell`. Screens remain 100% decoupled from router internals.

4. **Code Quality & Verification**:
   - Keep files concise (< 200 lines per widget).
   - Zero static analysis issues (`dart analyze` must always report 0 errors and 0 warnings).
