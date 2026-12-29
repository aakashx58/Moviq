# AGENTS.md

This file provides instructions for AI agents working on the Moviq project.

## Project Context

**Project:** Moviq

Everything moves with Moviq.  
**Framework:** Flutter (Dart)  
**Architecture:** Clean Architecture + Feature-Based Modular Structure  
**UI/UX:** Clean Minimal Design (responsive, accessible, performant)  
**State Management:** Bloc / Cubit (`flutter_bloc`) — Cubits + immutable Equatable/sealed states, provided at the app root via `MultiBlocProvider`
**Dependency Injection:** GetIt service locator (`sl` in `lib/core/di/injection_container.dart`)
**Routing:** Named routes (`Routes`) resolved by `AppRouter.onGenerateRoute`

## Core Skills Referenced

- `flutter-enterprise` - Feature-based clean architecture
- `flutter-ui-ux` - Clean minimal UI/UX development

## Architecture Rules (MUST FOLLOW)

### 1. Feature-Based Structure

Every feature lives under `lib/features/<feature_name>/` with this structure:

```
lib/features/<feature>/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── pages/
    ├── widgets/
    └── cubit/          # Cubit + immutable state (feature-local)
```

### 2. Dependency Rule

Dependencies point **inward**:
- Presentation → Domain ← Data
- Presentation never depends on Data
- Data never depends on Presentation
- Domain depends on nothing

### 3. Clean Architecture Layers

| Layer | Responsibility | Components |
|-------|---------------|------------|
| Presentation | UI + State Management | Pages, Widgets, Cubits |
| Domain | Business Logic | Entities, Use Cases, Repository Interfaces |
| Data | Data Implementation | Models, Data Sources, Repository Implementations |

## State Management

Moviq uses **Bloc / Cubit** exclusively (`flutter_bloc`):

- **Cubits** live in `presentation/cubit/` with an immutable state class (Equatable and/or sealed classes).
- **Global singletons** — `ThemeCubit`, `AuthCubit`, `ShipmentCubit` — are registered in GetIt and provided once in `lib/app.dart` with `BlocProvider.value`. `ShellCubit` is created per `MainShellPage`.
- Domain use cases are injected into Cubits; Cubits never touch data sources or repositories directly.
- Actions that return a result (`createShipment`, `cancelShipment`, `login`, `register`) return a typed value (`Shipment?`, `bool`) while also emitting loading/error/success state for the UI.
- No other state management library is used, and no code generation (`freezed`, `json_serializable`, `build_runner`) is used.

## Project Conventions

- **UI imports:** use `package:material_ui/material_ui.dart` (it re-exports `services.dart` and `widgets.dart`); do not add `package:flutter/material.dart`.
- **Brand & theme:** colors live in `AppColors` and semantic tokens in `MoviqColors` (`context.moviq`). Avoid hardcoded colors in widgets. Dark is the default theme; light theme is supported via `ThemeCubit`.
- **Fonts:** Plus Jakarta Sans (`AppTheme.fontFamily`, weights 400–700 in `assets/fonts/`).
- **Failures:** data/repository layers throw `Failure` subclasses (`AuthFailure`, `ServerFailure`, ...); Cubits catch them and emit user-friendly `errorMessage` state.
- **Demo data:** `AuthLocalDataSourceImpl` and `ShipmentRemoteDataSourceImpl` are in-memory data sources with seeded demo data and simulated latency. Keep them working when adding features until a real backend exists.
- **Routing:** register new screens in `Routes` (`lib/core/constants/route_constants.dart`) and `AppRouter.onGenerateRoute`. Non-string arguments use dedicated argument classes (e.g. `CreateShipmentArgs`).
- **Brand assets:** regenerate launcher icons and splash artwork with `python tool/generate_brand_assets.py` after changing `assets/images/logo.png`.

## UI/UX Guidelines

### Clean Minimal Design

- Use ample whitespace (16px, 24px, 32px grid)
- Limit color palette (primary, secondary, surface, error)
- Use `ThemeData` and `ColorScheme` consistently
- Prefer `const` constructors for widgets
- Use `ListView.builder` for long lists
- Implement `Semantics` for accessibility

### Responsive Layout

- Use `LayoutBuilder` and `MediaQuery` for breakpoints
- Mobile-first design approach
- Support portrait and landscape orientations

## Code Style

- Follow `flutter_lints` rules
- Use meaningful variable and function names
- Add doc comments for public APIs
- Keep functions small and focused (single responsibility)
- Use `final` and `const` where possible

## Testing Requirements

- Unit tests for domain layer (use cases, entities, pure rules such as `ShipmentPricing`)
- Cubit tests in `test/features/<feature>/` covering loading, success, filtering and error states
- Widget tests for presentation flows (`test/widget_test.dart` drives onboarding, guest home, login/orders and shipment detail)
- Other tests live under `test/core/utils/` and `test/features/shipments/` — follow the same layout for new tests
- Aim for 80%+ coverage on domain and data layers

## Git Workflow

1. Create feature branch from `main`
2. Implement changes following architecture rules
3. Run `flutter analyze` and fix issues
4. Run tests with `flutter test`
5. Commit with conventional commits (`feat:`, `fix:`, `refactor:`, `docs:`, `test:`)
6. Open Pull Request

## Commands

```bash
# Analyze code
flutter analyze

# Run tests
flutter test

# Get dependencies
flutter pub get

# Run app
flutter run

# Regenerate launcher icons and splash art from the logo (Python + Pillow)
python tool/generate_brand_assets.py
```

## Prohibited Practices

- ❌ Business logic in UI widgets
- ❌ Direct API calls from presentation layer
- ❌ Mixing state management solutions in one feature
- ❌ Skipping widget tests for new UI components
- ❌ Hardcoding API keys or secrets in source code
- ❌ Using `print()` for logging in production code
