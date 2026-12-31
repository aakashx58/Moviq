# TECH_DESIGN.md

## Technical Design Document

**Project:** Moviq — _Everything moves with Moviq._
**Framework:** Flutter 3.50+ / Dart 3.14+
**Architecture:** Clean Architecture + Feature-Based Modular
**State Management:** Bloc / Cubit (`flutter_bloc`)
**UI/UX:** Clean Minimal Design, dark-first, brand palette from the Moviq logo
**Version:** 1.1 (as built)

---

## 1. Architecture Overview

### 1.1 High-Level Architecture

The app follows **Clean Architecture** with a **feature-based modular structure**. Dependencies point inward:

```
Presentation Layer  →  Domain Layer  ←  Data Layer
     (UI + Cubit)      (Business Logic)   (Data Implementation)
```

- **Presentation** never imports data sources or repository implementations; it reads state from Cubits and invokes domain use cases through them.
- **Domain** has no Flutter or package dependencies beyond `equatable`; it defines entities, repository contracts and use cases.
- **Data** implements domain repository interfaces using models and data sources (currently in-memory demo sources).

### 1.2 Directory Structure (actual)

```
lib/
├── app.dart                         # MultiBlocProvider + MaterialApp (theme, router)
├── main.dart                        # SystemChrome, configureDependencies(), runApp()
├── core/                            # Shared across features
│   ├── constants/                   # AppConstants, Routes (named routes)
│   ├── di/                          # GetIt registrations (sl, configureDependencies)
│   ├── errors/                      # Failure hierarchy (ServerFailure, AuthFailure, ...)
│   ├── routing/                     # AppRouter.onGenerateRoute
│   ├── theme/                       # AppColors, MoviqColors, AppTheme, ThemeCubit
│   ├── utils/                       # Validators, Formatters
│   └── widgets/                     # MoviqLogo, BrandButton, AppTextField, StatusBadge, ...
└── features/
    ├── auth/
    │   ├── data/
    │   │   ├── datasources/auth_local_data_source.dart
    │   │   └── repositories/auth_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/auth_user.dart
    │   │   ├── repositories/auth_repository.dart
    │   │   └── usecases/{login,register,logout,get_current_user}_usecase.dart
    │   └── presentation/
    │       ├── cubit/{auth_cubit,auth_state}.dart
    │       ├── pages/{login_page,register_page}.dart
    │       └── widgets/auth_layout.dart
    ├── shipments/
    │   ├── data/
    │   │   ├── datasources/shipment_remote_data_source.dart   # in-memory demo source
    │   │   ├── models/shipment_model.dart
    │   │   └── repositories/shipment_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/{shipment,create_shipment_params}.dart
    │   │   ├── repositories/shipment_repository.dart
    │   │   ├── shipment_pricing.dart
    │   │   └── usecases/{get_shipments,get_shipment_by_id,create_shipment,cancel_shipment}_usecase.dart
    │   └── presentation/
    │       ├── cubit/{shipment_cubit,shipment_state}.dart
    │       ├── models/create_shipment_args.dart
    │       ├── pages/{orders_page,shipment_detail_page,create_shipment_page}.dart
    │       └── widgets/{shipment_card,shipment_visuals,tracking_timeline}.dart
    ├── onboarding/presentation/pages/onboarding_page.dart
    ├── shell/presentation/{cubit/shell_cubit.dart, pages/main_shell_page.dart, widgets/moviq_nav_bar.dart}
    ├── home/presentation/pages/home_page.dart
    ├── explore/presentation/pages/explore_page.dart
    ├── chats/presentation/{models/chat_models.dart, pages/{chats_page,chat_thread_page}.dart}
    └── profile/presentation/pages/profile_page.dart
```

The feature layout from the `flutter-enterprise` skill is preserved; features that are presentation-only today (home, explore, chats, profile, onboarding, shell) only contain a `presentation/` folder and will gain `data/` and `domain/` folders if/when they need their own business logic.

---

## 2. Technology Stack

| Category             | Technology                             | Version             | Purpose                                                                                |
| -------------------- | -------------------------------------- | ------------------- | -------------------------------------------------------------------------------------- |
| Framework            | Flutter                                | 3.50.3 (Dart 3.14+) | UI toolkit                                                                             |
| UI package           | `material_ui`                          | ^1.1.0              | Material 3 widgets for this Flutter release (replaces `package:flutter/material.dart`) |
| State Management     | `flutter_bloc` (Cubit)                 | ^9.1.4              | UI state, immutable states with `equatable` ^3.0.0                                     |
| Dependency Injection | `get_it`                               | ^9.3.0              | Service locator (`sl`)                                                                 |
| Routing              | Flutter `Navigator` + named routes     | SDK                 | `Routes` constants + `AppRouter.onGenerateRoute`                                       |
| Data (current)       | In-memory demo data sources            | —                   | Runs with no backend                                                                   |
| Fonts                | Plus Jakarta Sans (static TTF 400–700) | bundled             | Typography (`AppTheme.fontFamily`)                                                     |
| Testing              | `flutter_test`                         | SDK                 | Widget, unit and Cubit tests                                                           |
| Linting              | `flutter_lints`                        | ^6.0.0              | Static analysis                                                                        |
| Model generation     | None                                   | —                   | Hand-written models, Equatable states, no `build_runner`                               |

**Not yet adopted (planned for backend integration):** `dio` for HTTP, `flutter_secure_storage` for tokens, `hive`/`shared_preferences` for offline cache and preferences.

---

## 3. Data Flow

### 3.1 Feature Request Flow

```
User Action
    ↓
Page / Widget (presentation)
    ↓  context.read<ShipmentCubit>().createShipment(params)
Cubit (presentation)
    ↓
UseCase (domain)
    ↓
Repository interface (domain) ← implemented by → RepositoryImpl (data)
    ↓
Data Source (data) — AuthLocalDataSourceImpl / ShipmentRemoteDataSourceImpl (in-memory demo)
    ↓
Returns Model → Entity → UseCase → Cubit emits new State → BlocBuilder rebuilds UI
```

### 3.2 Error Handling

- Failures extend `Failure` (`lib/core/errors/failures.dart`) and carry a user-safe `message`:
  - `ServerFailure`, `AuthFailure`, `NotFoundFailure`, `ValidationFailure`, `CacheFailure`.
- Use cases return domain results directly (no `Either` wrapper): queries return the entity/list, commands return the created/updated entity or `bool`/`Unit`.
- Data sources throw `Failure` subclasses on business errors (e.g. wrong password → `AuthFailure('Incorrect email or password.')`).
- Cubits catch `Failure` and generic errors, emit loading/submitting flags plus an `errorMessage` in state, and return a typed result (`Shipment?`, `bool`) so pages can navigate or show feedback.
- Demo data sources simulate network latency (≈350–400 ms) so loading states are exercised.

### 3.3 Demo Data Sources

| Source                         | Seeded behaviour                                                                                                                                                                                                                                                                                                                |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `AuthLocalDataSourceImpl`      | One seeded account (`admin@moviq.com` / `password@123`, Moviq Admin, +234 801 555 0100); registration appends to an in-memory map (duplicate email rejected); guest user via `AuthUser.guest()`                                                                                                                                 |
| `ShipmentRemoteDataSourceImpl` | Six seeded shipments (`MVQ-8F2K1A`, `MVQ-3T9X2B`, `MVQ-6D4M7C`, `MVQ-1P8R5D`, `MVQ-9W3E6F`, `MVQ-5C2Y8G`) with timeline events relative to `DateTime.now()`; create prepends a new shipment with a generated tracking number and an initial `Order placed` event; cancel strips pending timeline events and appends `Cancelled` |

> Despite its name, `ShipmentRemoteDataSourceImpl` is currently an in-memory implementation of the `ShipmentRemoteDataSource` contract. Swapping in a Dio-backed implementation later requires no changes above the data layer.

---

## 4. State Management Strategy

Moviq uses **Bloc / Cubit only** (`flutter_bloc`). There is no Provider/Riverpod/GetX state code.

| Cubit           | Scope                                       | State                                                                                                                                     | Responsibilities                                            |
| --------------- | ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| `ThemeCubit`    | App singleton (GetIt, `BlocProvider.value`) | `ThemeMode`                                                                                                                               | Dark (default) / light toggle from Profile settings         |
| `AuthCubit`     | App singleton                               | sealed `AuthState`: `AuthInitial`, `AuthLoading`, `AuthAuthenticated(AuthUser)`, `AuthUnauthenticated`, `AuthError(String)`               | Restore session, login, register, continue as guest, logout |
| `ShipmentCubit` | App singleton                               | `ShipmentState` (Equatable): `isLoading`, `isSubmitting`, `shipments`, `filter`, `query`, `errorMessage` + derived counters/filtered list | Load, filter (`ShipmentsFilter`), search, create, cancel    |
| `ShellCubit`    | Per `MainShellPage`                         | selected tab index (0–3)                                                                                                                  | Bottom navigation across Home / Explore / Orders / Chats    |

Pattern used in Cubits:

```dart
class ShipmentCubit extends Cubit<ShipmentState> {
  ShipmentCubit(this._getShipments, this._createShipment, this._cancelShipment)
      : super(const ShipmentState());

  Future<Shipment?> createShipment(CreateShipmentParams params) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    try {
      final created = await _createShipment(params);
      emit(state.copyWith(isSubmitting: false, shipments: [created, ...state.shipments]));
      return created;
    } on Failure catch (failure) {
      emit(state.copyWith(isSubmitting: false, errorMessage: failure.message));
      return null;
    }
  }
}
```

Rules:

- One state-management approach across the whole app; widgets never contain business rules.
- States are immutable (`Equatable` or `sealed`) and carry derived getters (e.g. `filteredShipments`, `activeCount`) so widgets stay declarative.
- Duplicate/no-op emits are avoided (e.g. `setFilter` returns early when unchanged).
- Global Cubits are created once in GetIt and provided with `BlocProvider.value` from `MoviqApp`; tests can provide their own instances via `MultiBlocProvider`.

---

## 5. Dependency Injection

`lib/core/di/injection_container.dart` exposes `sl` (`GetIt.instance`) and `configureDependencies()`, called from `main()` before `runApp()`:

```dart
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl.registerLazySingleton<ThemeCubit>(ThemeCubit.new);

  sl.registerLazySingleton<AuthLocalDataSource>(AuthLocalDataSourceImpl.new);
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl<AuthLocalDataSource>()));
  sl.registerFactory(() => LoginUseCase(sl<AuthRepository>()));
  // ... RegisterUseCase, LogoutUseCase, GetCurrentUserUseCase
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(/* use cases */));

  sl.registerLazySingleton<ShipmentRemoteDataSource>(ShipmentRemoteDataSourceImpl.new);
  sl.registerLazySingleton<ShipmentRepository>(() => ShipmentRepositoryImpl(sl<ShipmentRemoteDataSource>()));
  sl.registerFactory(() => GetShipmentsUseCase(sl<ShipmentRepository>()));
  // ... GetShipmentByIdUseCase, CreateShipmentUseCase, CancelShipmentUseCase
  sl.registerLazySingleton<ShipmentCubit>(() => ShipmentCubit(/* use cases */));
}
```

- Data sources, repositories and global Cubits are lazy singletons; use cases are factories.
- `AuthCubit` and `ShipmentCubit` take positional private constructor parameters.
- Widget tests reset GetIt (`sl.reset()`) and register their own dependencies, or wrap pages with explicit `BlocProvider`s.

---

## 6. Routing & Navigation

Named routes are declared in `lib/core/constants/route_constants.dart` (`Routes`) and resolved by `AppRouter.onGenerateRoute` in `lib/core/routing/app_router.dart`.

| Route constant                | Path                | Screen                                            | Arguments                                                         |
| ----------------------------- | ------------------- | ------------------------------------------------- | ----------------------------------------------------------------- |
| `Routes.onboarding` (initial) | `/`                 | `OnboardingPage`                                  | —                                                                 |
| `Routes.login`                | `/login`            | `LoginPage`                                       | —                                                                 |
| `Routes.register`             | `/register`         | `RegisterPage`                                    | —                                                                 |
| `Routes.shell`                | `/shell`            | `MainShellPage` (Home / Explore / Orders / Chats) | —                                                                 |
| `Routes.createShipment`       | `/shipments/create` | `CreateShipmentPage`                              | `CreateShipmentArgs?` (prefill origin, destination, service type) |
| `Routes.shipmentDetail`       | `/shipments/detail` | `ShipmentDetailPage`                              | `String` shipment id                                              |
| `Routes.profile`              | `/profile`          | `ProfilePage`                                     | —                                                                 |

Unknown routes fall back to onboarding. `ShellCubit` handles tab changes inside `MainShellPage` using an `IndexedStack` so each tab keeps its state. `go_router` is not used at this time.

---

## 7. Theme & Design System

- **Brand palette** (`AppColors`): primary `#FD8D1B`, amber `#FBA52A`, deep orange `#EF6714`, ink `#1A0F02`; dark canvas `#0A0A0B`, surface `#141416`, surfaceElevated `#1C1C1F`, surfaceHigh `#27272B`, outline `#2E2E33`; accents green `#90DF60`, teal `#13C682`, magenta `#DB12AB`, pink `#FF4D8D`, blue `#3B82F6`, purple `#8B5CF6`, amber `#F59E0B`, danger `#FF5A5F`. A light palette is defined alongside the dark one.
- **Semantic tokens:** `MoviqColors extends ThemeExtension<MoviqColors>` is registered in both `AppTheme.dark` and `AppTheme.light`; widgets read it via `context.moviq` (background, surface, surfaceElevated, surfaceHigh, outline, textPrimary, textSecondary, textMuted, primary, onPrimary, success, warning, danger, ...).
- **Typography:** Plus Jakarta Sans 400/500/600/700 (`AppTheme.fontFamily = 'PlusJakartaSans'`), display/headline/title/body/label styles defined in `AppTheme`.
- **Components:** `AppTheme` configures `AppBarThemeData`, `InputDecorationThemeData`, chips, buttons, bottom sheets, dialogs and navigation bars for Material 3.
- **Theme switching:** `ThemeCubit` holds `ThemeMode` (dark by default). `MoviqApp` rebuilds `MaterialApp` with `theme`, `darkTheme` and `themeMode`.
- **Brand assets:** `MoviqLogo` renders `assets/images/logo.png`; launcher icons and splash screens are generated from the same file.

---

## 8. Domain Rules

### 8.1 Shipments

- `Shipment` fields: `id`, `trackingNumber`, `serviceType`, `status`, `origin`, `destination`, `recipientName`, `recipientPhone`, `weightKg`, `price`, `createdAt`, `estimatedDelivery`, `timeline`, `notes`, `currentLocation`.
- `ShipmentStatus`: `pending`, `pickedUp`, `inTransit`, `outForDelivery`, `delivered`, `cancelled`; `isActive` is true for every status except `delivered` and `cancelled`.
- `ServiceType`: `delivery`, `pickup`, `freight`, `storage`, `bike`.
- `ShipmentEvent`: `title`, `description`, `time`, `done` — rendered by `TrackingTimeline`.
- Filters (`ShipmentsFilter`): `all`, `active`, `delivered`, `cancelled`. Search matches tracking number, origin, destination or recipient name (case-insensitive).
- Cancel rules: the repository returns an updated copy whose pending (`done == false`) timeline events are removed and a final `Cancelled` event is appended; `ShipmentCubit` replaces the item in place.

### 8.2 Pricing (`ShipmentPricing.estimate`)

| Service  | Base ($) | Per kg ($) |
| -------- | -------- | ---------- |
| Delivery | 3,500    | 350        |
| Pickup   | 3,000    | 300        |
| Freight  | 12,000   | 150        |
| Storage  | 5,000    | 100        |
| Bike     | 1,800    | 500        |

`price = base + perKg × weightKg`, with non-finite or `<= 0` weights treated as `0`. Pure Dart, unit-tested in `test/features/shipments/shipment_pricing_test.dart`.

### 8.3 Formatting

`Formatters` (`lib/core/utils/formatters.dart`): dollar currency (`$4,200`), short date (`29 Dec 2026`) and 12-hour time (`2:05 PM`).

---

## 9. API Design (planned backend)

The demo data sources mirror the contracts below so a Dio-backed implementation can replace them without touching Cubits or pages.

### 9.1 Endpoints

| Method | Endpoint                    | Description          |
| ------ | --------------------------- | -------------------- |
| POST   | /api/v1/auth/login          | User login           |
| POST   | /api/v1/auth/register       | User registration    |
| POST   | /api/v1/auth/logout         | User logout          |
| POST   | /api/v1/auth/password-reset | Password reset       |
| GET    | /api/v1/shipments           | List shipments       |
| POST   | /api/v1/shipments           | Create shipment      |
| GET    | /api/v1/shipments/:id       | Get shipment detail  |
| PATCH  | /api/v1/shipments/:id       | Update shipment      |
| DELETE | /api/v1/shipments/:id       | Cancel shipment      |
| GET    | /api/v1/tracking/:id        | Get tracking info    |
| GET    | /api/v1/dashboard/stats     | Dashboard statistics |

### 9.2 Authentication & Response Format

- Bearer token in the `Authorization` header; access + refresh tokens; refresh on `401`; tokens kept in `flutter_secure_storage`.
- Standard envelope: `{ "success": true, "data": { ... }, "message": "Optional message", "timestamp": "2026-12-29T10:00:00Z" }`.
- Network stack: Dio with auth-token, logging (debug only) and error-mapping interceptors; base URL from environment configuration.

---

## 10. Local Storage & Offline (planned)

- **Secure storage (`flutter_secure_storage`):** auth tokens and sensitive session data.
- **Regular storage (Hive / SharedPreferences):** cached shipments, theme preference and non-sensitive settings. Today `ThemeCubit` keeps its value in memory for the session.
- **Offline strategy:** cache API responses with timestamps, serve cached data while offline, sync pending actions when connectivity returns, and show an offline indicator.

---

## 11. Security Design

- No API keys or secrets are committed; future configuration comes from `.env`/`--dart-define` (`.env` is ignored by git).
- Demo credentials are documented test fixtures only; passwords are not persisted outside the in-memory demo data source.
- Production: OAuth 2.0 / JWT, HTTPS only, certificate pinning, encrypted token storage, no sensitive data in logs, obfuscation for release builds, dependency scanning via `flutter pub outdated`.
- See `docs/SECURITY.md` for the full policy.

---

## 12. Testing Strategy

### 12.1 Current test suite (14 tests)

| File                                                 | Type   | Coverage                                                                                                                      |
| ---------------------------------------------------- | ------ | ----------------------------------------------------------------------------------------------------------------------------- |
| `test/widget_test.dart`                              | Widget | Onboarding brand/entry actions; guest home dashboard; demo login → orders → status filter; shipment detail + tracking history |
| `test/core/utils/formatters_test.dart`               | Unit   | Naira currency, date and 12-hour time formatting                                                                              |
| `test/features/shipments/shipment_pricing_test.dart` | Unit   | Delivery pricing rule, invalid weights                                                                                        |
| `test/features/shipments/shipment_cubit_test.dart`   | Cubit  | Load + counters, filter/search, create prepends, cancel updates in place, load failure message                                |

Widget tests build the real `MoviqApp` with freshly registered GetIt dependencies; `sl.reset()` runs between tests.

### 12.2 Planned

| Test Type   | Layer                               | Tool                                    | Coverage Target |
| ----------- | ----------------------------------- | --------------------------------------- | --------------- |
| Unit        | Domain (use cases, entities, rules) | `flutter_test`                          | 80%+            |
| Cubit       | Presentation state                  | `flutter_test` (+ `bloc_test` optional) | Key transitions |
| Widget      | Presentation flows                  | `flutter_test`                          | 70%+            |
| Integration | End-to-end critical paths           | `integration_test`                      | Critical paths  |

Additional coverage to add: `AuthCubit` and auth use cases, `ShellCubit`, create-shipment validation, data source/model mapping, light theme rendering.

---

## 13. Build & Release

### 13.1 Commands

```bash
flutter pub get
flutter analyze          # expect: No issues found!
flutter test             # expect: all tests passed
flutter run              # run on connected device/emulator
flutter build apk --debug
```

### 13.2 Branding & Platform Assets

- **App name:** `Moviq` (`android:label`, iOS `CFBundleDisplayName` / `CFBundleName`; `AppConstants.appName`).
- **Launcher icons:** `tool/generate_brand_assets.py` crops the rounded tile from `assets/images/logo.png` and writes:
  - Android legacy `mipmap-{m,h,xh,xxh,xxxh}dpi/ic_launcher.png` (48–192 px).
  - Android adaptive icon: `mipmap-anydpi-v26/ic_launcher.xml` + `mipmap-*/ic_launcher_foreground.png` (tile at 72/108 dp) on `@color/ic_launcher_background` (`#0A0A0B`).
  - iOS `AppIcon.appiconset` (15 PNGs incl. 1024 px marketing icon).
- **Splash / launch screen:** Android `launch_background.xml` (dark `#0A0A0B` + centered 104 dp `launch_logo.png` in `drawable-*/`), Android 12+ `values-v31/styles.xml` and `values-night-v31/styles.xml` (`windowSplashScreenBackground` / `windowSplashScreenAnimatedIcon`), iOS `LaunchScreen.storyboard` (dark background + 96 pt `LaunchImage`).
- **Platforms present:** `android/`, `ios/`. Web/Windows folders are not generated in this workspace.

### 13.3 Release Checklist

- [ ] Bump version in `pubspec.yaml`
- [ ] Update changelog
- [x] Run `flutter analyze` (no errors)
- [x] Run `flutter test` (all passing)
- [ ] Test on physical device (Android + iOS)
- [ ] Enable code obfuscation
- [ ] Sign release builds

---

## 14. Monitoring & Analytics (Future)

- Crash reporting (Firebase Crashlytics), performance monitoring and product analytics.
- Debug-only logging; no sensitive payloads in logs.

---

## 15. Dependencies (pubspec.yaml, as built)

### Production

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0
  cupertino_icons: ^1.0.8
  flutter_bloc: ^9.1.4
  get_it: ^9.3.0
  equatable: ^3.0.0
```

### Development

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

### Planned additions (backend phase)

```yaml
  dio: ^5.x                 # HTTP client
  flutter_secure_storage: ^9.x
  hive: ^2.x / shared_preferences: ^2.x
  intl: ^0.19.x             # localization/date formatting if needed
  bloc_test: ^9.x           # optional Cubit test helpers
  integration_test: { sdk: flutter }
```

### Assets

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
  fonts:
    - family: PlusJakartaSans # 400 / 500 / 600 / 700
```
