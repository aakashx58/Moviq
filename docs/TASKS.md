# TASKS.md

## Moviq - Task Breakdown

**Status:** In Progress (MVP demo complete; backend integration pending)
**Version:** 1.1
**Legend:** ✅ Done · 🟡 Partial · ⬜ Pending

---

## Phase 1: Project Setup & Core Structure

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| P1-01 | Initialize Flutter project | Flutter project with `android/` and `ios/` platforms (web/windows folders not generated in this workspace) | ✅ Done | P0 |
| P1-02 | Configure dependencies | `pubspec.yaml`: `material_ui`, `flutter_bloc`, `get_it`, `equatable`, `cupertino_icons`; fonts and assets registered | ✅ Done | P0 |
| P1-03 | Set up directory structure | `lib/core/`, `lib/features/` (data/domain/presentation), `test/`, `docs/`, `tool/` | ✅ Done | P0 |
| P1-04 | Configure DI (GetIt) | `sl` service locator + `configureDependencies()` in `lib/core/di/injection_container.dart` | ✅ Done | P0 |
| P1-05 | Configure navigation | Named routes (`Routes`) + `AppRouter.onGenerateRoute` (typed args for detail/create) instead of go_router | ✅ Done | P0 |
| P1-06 | Set up theme (clean minimal) | `AppColors`, `MoviqColors` ThemeExtension, `AppTheme.dark`/`light`, `ThemeCubit`, Plus Jakarta Sans | ✅ Done | P0 |
| P1-07 | Configure analysis_options.yaml | `flutter_lints` with build/android/ios excluded; `flutter analyze` clean | ✅ Done | P1 |
| P1-08 | Set up .env and environment config | API base URL, keys, flavor config (not needed by in-memory demo sources) | ⬜ Pending | P1 |
| P1-09 | Add .gitignore | Flutter-standard gitignore | ✅ Done | P0 |
| P1-10 | Write README.md | Project documentation reflecting final stack and features | ✅ Done | P0 |

---

## Phase 2: Core Module

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| C2-01 | Create core/constants | `AppConstants` (app name, demo credentials, latency) and `Routes` | ✅ Done | P0 |
| C2-02 | Create core/errors | `Failure` hierarchy: `ServerFailure`, `AuthFailure`, `NotFoundFailure`, `ValidationFailure`, `CacheFailure` | ✅ Done | P0 |
| C2-03 | Create core/network | Dio client, interceptors, API service (demo uses in-memory data sources) | ⬜ Pending | P0 |
| C2-04 | Create core/utils | `Validators` (email, password, required, phone) and `Formatters` (naira, date, 12h time) | ✅ Done | P1 |
| C2-05 | Create core/widgets | `MoviqLogo`, `BrandButton`, `AppTextField`, `StatusBadge`, `SectionHeader`, `MoviqIconButton`, `MoviqAppBar`, `EmptyState` | ✅ Done | P0 |
| C2-06 | Implement auth token interceptor | Auto-add Bearer token to requests | ⬜ Pending | P0 |
| C2-07 | Implement error handler interceptor | Map HTTP errors to Failure classes | ⬜ Pending | P0 |

---

## Phase 3: Authentication Feature

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| A3-01 | Auth domain: User entity | `AuthUser` (id, name, email, phone, isGuest) | ✅ Done | P0 |
| A3-02 | Auth domain: Repository interface | `AuthRepository` with login, register, logout, currentUser | ✅ Done | P0 |
| A3-03 | Auth domain: Use cases | `LoginUseCase`, `RegisterUseCase`, `LogoutUseCase`, `GetCurrentUserUseCase` | ✅ Done | P0 |
| A3-04 | Auth data: Models | Hand-written `AuthUser` + credential params (no codegen) | ✅ Done | P0 |
| A3-05 | Auth data: Data sources | In-memory `AuthLocalDataSourceImpl` (seeded demo account + registration); remote API + secure storage pending | 🟡 Partial | P0 |
| A3-06 | Auth data: Repository impl | `AuthRepositoryImpl` with simulated latency and `AuthFailure` mapping | ✅ Done | P0 |
| A3-07 | Auth presentation: Cubit | `AuthCubit` + sealed `AuthState` (initial/loading/authenticated/unauthenticated/error) | ✅ Done | P0 |
| A3-08 | Auth presentation: Login page | Clean minimal login UI with validation, demo autofill, guest mode | ✅ Done | P0 |
| A3-09 | Auth presentation: Register page | Clean minimal register UI with validation | ✅ Done | P0 |
| A3-10 | Auth presentation: Password reset | Forgot password flow | ⬜ Pending | P1 |
| A3-11 | Auth: Unit tests | Test auth use cases, data source and `AuthCubit` | ⬜ Pending | P1 |
| A3-12 | Auth: Widget tests | Login/register/guest flows covered in `test/widget_test.dart` | ✅ Done | P1 |

---

## Phase 4: Dashboard Feature

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| D4-01 | Dashboard domain: Shipment entity | `Shipment`, `ShipmentEvent`, `ShipmentStatus`, `ServiceType` | ✅ Done | P0 |
| D4-02 | Dashboard domain: Use cases | Counters derived in `ShipmentState`/`ShipmentCubit` (`activeCount`, `deliveredCount`, `totalCount`) rather than separate dashboard use cases | ✅ Done | P0 |
| D4-03 | Dashboard data: Models & Repository | `ShipmentModel`, `ShipmentRemoteDataSourceImpl` (in-memory seed), `ShipmentRepositoryImpl` | ✅ Done | P0 |
| D4-04 | Dashboard presentation: Cubit | Shared `ShipmentCubit` with loading/error/counters | ✅ Done | P0 |
| D4-05 | Dashboard presentation: Dashboard page | Home dashboard + profile stats (active, delivered, total) | ✅ Done | P0 |
| D4-06 | Dashboard: Widget tests | Guest home dashboard flow in `test/widget_test.dart` | ✅ Done | P1 |

---

## Phase 5: Shipments Feature

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| S5-01 | Shipments domain: Use cases | `GetShipments`, `GetShipmentById`, `CreateShipment`, `CancelShipment`; `UpdateShipment` pending | 🟡 Partial | P0 |
| S5-02 | Shipments data: Repository & Data sources | In-memory CRUD: list, get, create (generated tracking ID + timeline), cancel (strip pending events, append Cancelled) | ✅ Done | P0 |
| S5-03 | Shipments presentation: State management | `ShipmentCubit` + `ShipmentState` (list, filter, search, create, cancel, submitting/error flags) | ✅ Done | P0 |
| S5-04 | Shipments presentation: Shipment list page | `OrdersPage`: status filter chips, search, empty state, pull-to-refresh | ✅ Done | P0 |
| S5-05 | Shipments presentation: Shipment detail page | `ShipmentDetailPage`: summary, route, timeline, cancel action | ✅ Done | P0 |
| S5-06 | Shipments presentation: Create shipment form | `CreateShipmentPage`: validation, service type picker, live price estimate, success sheet | ✅ Done | P0 |
| S5-07 | Shipments: Unit tests | `ShipmentPricing` + `ShipmentCubit` tests (5 Cubit tests) | ✅ Done | P1 |
| S5-08 | Shipments: Widget tests | Orders filter and shipment detail/timeline flows in `test/widget_test.dart` | ✅ Done | P1 |

---

## Phase 6: Tracking Feature

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| T6-01 | Tracking domain: Use cases | Timeline events live on `Shipment`; dedicated `GetTrackingInfo`/`GetTrackingHistory` use cases pending | 🟡 Partial | P0 |
| T6-02 | Tracking data: Repository & Data sources | Live tracking API implementation | ⬜ Pending | P0 |
| T6-03 | Tracking presentation: State management | Real-time tracking updates | ⬜ Pending | P0 |
| T6-04 | Tracking presentation: Map page | Interactive map with shipment location | ⬜ Pending | P0 |
| T6-05 | Tracking presentation: History timeline | `TrackingTimeline` widget (done/pending steps with times) in shipment detail | ✅ Done | P1 |
| T6-06 | Tracking: Widget tests | Shipment detail test verifies tracking history | ✅ Done | P1 |

---

## Phase 7: Profile Feature

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| P7-01 | Profile domain: Use cases | GetProfile, UpdateProfile, ChangePassword | ⬜ Pending | P1 |
| P7-02 | Profile data: Repository & Data sources | Profile API implementation | ⬜ Pending | P1 |
| P7-03 | Profile presentation: Profile page | View profile, stats and settings; editing profile info pending | 🟡 Partial | P1 |
| P7-04 | Profile presentation: Settings | Dark/light appearance toggle (`ThemeCubit`), notification switch, personal info/help/about sheets, logout / exit guest | ✅ Done | P2 |
| P7-05 | Profile: Widget tests | Test profile pages | ⬜ Pending | P2 |

---

## Phase 8: Testing & Polish

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| P8-01 | Unit tests coverage | 14 tests passing (formatters, pricing, `ShipmentCubit`, 4 widget flows); auth use cases/Cubit and full 80% target pending | 🟡 Partial | P1 |
| P8-02 | Widget tests coverage | Core flows covered; profile, create-shipment, explore and chats flows pending | 🟡 Partial | P1 |
| P8-03 | Integration tests | End-to-end critical flows | ⬜ Pending | P1 |
| P8-04 | Accessibility audit | Screen reader, contrast, touch targets (Semantics used across key widgets; formal audit pending) | ⬜ Pending | P1 |
| P8-05 | Performance audit | 60fps, app launch time, memory | ⬜ Pending | P1 |
| P8-06 | Bug fixing | Fix issues found during testing | ⬜ Pending | P0 |
| P8-07 | Release build | Debug APK builds (`flutter build apk --debug`); signed release APK/IPA pending | 🟡 Partial | P0 |

---

## Phase 9: Documentation & Review

| ID | Task | Description | Status | Priority |
|----|------|-------------|--------|----------|
| D9-01 | Update README.md | Reflects final stack, features, demo data, brand assets and roadmap | ✅ Done | P1 |
| D9-02 | Update progress.md | Completed tasks and milestone status recorded | ✅ Done | P1 |
| D9-03 | Code review | Self-review against `REVIEW-CHECKLIST.md`; `flutter analyze` clean | ✅ Done | P0 |
| D9-04 | Security review | No secrets in source, `.env` ignored; token storage/HTTPS controls pending backend | 🟡 Partial | P0 |
| D9-05 | Final QA | Full app test on physical devices/emulators (none connected in this environment) | ⬜ Pending | P0 |

---

## Progress Summary

- **Total Tasks:** 66
- **Completed:** 41
- **Partial:** 8
- **Pending:** 17
- **In Progress:** 0

## Milestones

| Milestone | Target Date | Status |
|-----------|-------------|--------|
| M1: Project Setup Complete | TBD | ✅ Done |
| M2: Auth Feature Complete | TBD | ✅ Done (demo auth; password reset pending) |
| M3: Core Features (Dashboard, Shipments) | TBD | ✅ Done (in-memory data) |
| M4: Tracking & Profile | TBD | 🟡 Partial (timeline + profile/settings UI; live map & profile editing pending) |
| M5: Testing & Polish | TBD | 🟡 In Progress |
| M6: Release Ready | TBD | ⬜ Not Started |
