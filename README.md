<p align="center">
  <img src="assets/images/logo.png" alt="Moviq Logo" width="120" height="120">
</p>

# Moviq

**Everything moves with Moviq.**

A clean, minimal, enterprise-grade Flutter logistics app built with feature-based clean architecture, Bloc/Cubit state management and a dark-first design system derived from the Moviq brand.

---

## Overview

Moviq is a mobile-first logistics app for customers, couriers and small logistics teams. The current build is a fully interactive demo that runs with **no backend**: authentication and shipments are backed by in-memory data sources seeded with realistic sample data, so every flow works out of the box.

What you can do in the app today:

- Walk through the animated onboarding screen and continue as a guest or sign in.
- Log in with the seeded demo account or register a new in-memory account.
- Explore a personalised home dashboard with quick actions, pickup/delivery tabs, route summary and active shipments.
- Browse and search service categories on the Explore tab.
- View all orders, filter by status, search by tracking ID / city / item, and open a shipment's detail with a tracking timeline.
- Create a shipment with pickup/drop-off, service type, weight and an estimated price (dynamic pricing rule lives in the domain layer).
- Cancel an active shipment from its detail page.
- Chat with the Moviq support team in a local demo thread.
- Open Profile for shipment statistics, dark/light appearance toggle, notification preference, personal info, help, about and logout (or exit guest mode).

### Demo credentials

| Field    | Value             |
| -------- | ----------------- |
| Email    | `admin@moviq.com` |
| Password | `password@123`    |
| Name     | Moviq Admin       |

Guest mode is available from onboarding and from the login screen. New registrations are stored in memory for the lifetime of the app process.

---

## Tech Stack

| Layer                | Technology                                                                        |
| -------------------- | --------------------------------------------------------------------------------- |
| Framework            | Flutter 3.50+ / Dart 3.14+                                                        |
| UI toolkit           | `material_ui` (Material 3 widgets for the current Flutter SDK)                    |
| Architecture         | Clean Architecture + feature-based modular structure                              |
| State management     | **Bloc / Cubit** (`flutter_bloc` 9.x) — no codegen, sealed/Equatable states       |
| Dependency injection | **GetIt** (`sl` service locator, wired in `lib/core/di/injection_container.dart`) |
| Routing              | Named routes + `onGenerateRoute` (`lib/core/routing/app_router.dart`)             |
| Data                 | In-memory demo data sources (no network or database required)                     |
| Fonts                | Plus Jakarta Sans (bundled static weights 400–700)                                |
| Testing              | `flutter_test` (widget, unit and Cubit tests)                                     |
| Linting              | `flutter_lints` via `analysis_options.yaml`                                       |

No `build_runner` / code generation is used: models are hand-written and states use Equatable.

---

## Project Structure

```
Moviq/
├── lib/
│   ├── app.dart                     # MultiBlocProvider + MaterialApp (theme + router)
│   ├── main.dart                    # SystemChrome, DI setup, runApp
│   ├── core/
│   │   ├── constants/               # AppConstants, Routes (named routes)
│   │   ├── di/                      # GetIt registrations (sl)
│   │   ├── errors/                  # Failure hierarchy (ServerFailure, AuthFailure, ...)
│   │   ├── routing/                 # AppRouter.onGenerateRoute
│   │   ├── theme/                   # AppColors, MoviqColors ThemeExtension, AppTheme, ThemeCubit
│   │   ├── utils/                   # Validators, Formatters (naira, dates, 12h time)
│   │   └── widgets/                 # MoviqLogo, BrandButton, AppTextField, StatusBadge, ...
│   └── features/
│       ├── auth/                    # AuthUser, repository, 4 use cases, AuthCubit, login/register
│       ├── shipments/               # Shipment, pricing rule, repo, 4 use cases, ShipmentCubit,
│       │                            # orders list, detail, create form, tracking timeline
│       ├── onboarding/              # Animated onboarding page
│       ├── shell/                   # ShellCubit, MoviqNavBar, MainShellPage (4 tabs)
│       ├── home/                    # Home dashboard
│       ├── explore/                 # Service categories
│       ├── chats/                   # Support conversations + local thread
│       └── profile/                 # Profile, stats, settings sheets
├── test/
│   ├── widget_test.dart             # 4 end-to-end widget flow tests
│   ├── core/utils/formatters_test.dart
│   └── features/shipments/          # ShipmentCubit + ShipmentPricing tests
├── assets/
│   ├── images/logo.png              # Moviq brand mark (source for launcher/splash icons)
│   └── fonts/                       # Plus Jakarta Sans + OFL.txt
├── tool/
│   └── generate_brand_assets.py     # Regenerates Android/iOS launcher icons + splash art
├── docs/                            # PRD, technical design, tasks, progress, security, agent guide
├── android/                         # Moviq label, adaptive launcher icon, dark splash
├── ios/                             # Moviq display name, AppIcon set, dark launch screen
├── pubspec.yaml
└── README.md
```

Each feature follows `data/` → `domain/` ← `presentation/`; dependencies point inward, and presentation never imports data sources directly. See [docs/TECH_DESIGN.md](docs/TECH_DESIGN.md) for details.

---

## Design System

The palette is sampled from the logo and the dark UI reference in `docs/design/ui-reference.jpg`.

| Token                   | Dark value                        | Use                                    |
| ----------------------- | --------------------------------- | -------------------------------------- |
| Primary                 | `#FD8D1B`                         | Brand orange, primary actions, accents |
| Amber                   | `#FBA52A`                         | Secondary brand accent                 |
| Deep orange             | `#EF6714`                         | Gradient end / pressed accent          |
| Canvas                  | `#0A0A0B`                         | App background (dark)                  |
| Surface                 | `#141416`                         | Cards and sheets                       |
| Surface elevated        | `#1C1C1F`                         | Raised cards, inputs                   |
| Surface high            | `#27272B`                         | Selected pills, chips                  |
| Outline                 | `#2E2E33`                         | Borders and dividers                   |
| Success / Teal / Danger | `#90DF60` / `#13C682` / `#FF5A5F` | Status semantics                       |

- `MoviqColors extends ThemeExtension<MoviqColors>` exposes semantic tokens through `context.moviq`; both dark and light themes are wired in `AppTheme`.
- Dark is the default appearance; the user can switch to light from **Profile → Dark appearance** (`ThemeCubit`).
- Typography uses **Plus Jakarta Sans** at 400/500/600/700.
- The minimal UI principles (spacing scale, restrained palette, `const` widgets, `ListView.builder`, `Semantics`) come from the `flutter-ui-ux` skill.

---

## Getting Started

### Prerequisites

- Flutter SDK 3.50+ (Dart 3.14+) with the `material_ui`-capable toolchain
- Android Studio / Xcode for platform builds, or a connected device/emulator

### Run

```bash
flutter pub get
flutter run
```

The app opens on onboarding. Choose **Get started** to log in with the demo account, **Create account** to register, or **Continue as guest** to explore.

### Quality checks

```bash
flutter analyze   # 0 issues
flutter test      # 14 tests: widget flows, Cubit, pricing, formatters
```

### Regenerating brand assets

Launcher icons (Android legacy + adaptive, iOS AppIcon set) and splash artwork were generated from `assets/images/logo.png`:

```bash
python tool/generate_brand_assets.py   # requires Pillow
```

---

## Platform Notes

- **Android** — app label `Moviq`, adaptive icon (`mipmap-anydpi-v26`), legacy mipmaps for all densities, dark splash for pre-Android 12 and Android 12+ (`values-v31`).
- **iOS** — `CFBundleDisplayName`/`CFBundleName` `Moviq`, full AppIcon set, dark launch screen with the brand mark.
- **Web / Windows** — platform folders are not generated in this workspace; run `flutter create --platforms=web,windows .` if you need them. The Dart code is platform-agnostic.

---

## Features

| Area               | Status  | Notes                                                                                       |
| ------------------ | ------- | ------------------------------------------------------------------------------------------- |
| Onboarding         | Done    | Animated cargo pattern, brand entrance, language pill                                       |
| Auth (demo)        | Done    | Login, register, guest mode, logout, simulated latency; password reset pending              |
| Home dashboard     | Done    | Location header, search, quick actions, pickup/delivery tabs, route card, active shipments  |
| Explore            | Done    | Search, categories, promo banner, responsive grid                                           |
| Orders / Shipments | Done    | List, status filter chips, search, detail, create with live estimate, cancel                |
| Tracking           | Partial | Timeline in shipment detail; live map + push updates pending                                |
| Chats              | Demo    | Local support thread with optimistic send                                                   |
| Profile & settings | Partial | Stats, dark/light toggle, notification switch, info sheets, logout; profile editing pending |

### Pricing rule

`ShipmentPricing.estimate(type, weightKg)` in `lib/features/shipments/domain/shipment_pricing.dart`:

| Service  | Base ($) | Per kg ($) |
| -------- | -------- | ---------- |
| Delivery | 3,500    | 350        |
| Pickup   | 3,000    | 300        |
| Freight  | 12,000   | 150        |
| Storage  | 5,000    | 100        |
| Bike     | 1,800    | 500        |

Invalid weights (non-finite or ≤ 0) are treated as 0 kg.

### Demo seed data

- Seeded account: Moviq Admin (`admin@moviq.com` / `password@123`).
- Six seeded shipments (`MVQ-8F2K1A`, `MVQ-3T9X2B`, `MVQ-6D4M7C`, `MVQ-1P8R5D`, `MVQ-9W3E6F`, `MVQ-5C2Y8G`) covering delivered, in-transit, pending, cancelled and freight/bike services, each with timeline events relative to "now".
- Cancelling a shipment removes pending timeline events and appends a `Cancelled` entry.

---

## Roadmap

- Replace in-memory data sources with a real API client (Dio), secure token storage and offline cache.
- Password reset and persisted sessions.
- Live map tracking and push notifications.
- Profile editing and password change.
- Integration tests, accessibility and performance audits, release signing.

Task-level status lives in [docs/TASKS.md](docs/TASKS.md) and [docs/progress.md](docs/progress.md).

---

## Documentation

- [docs/AGENTS.md](docs/AGENTS.md) — AI agent instructions and architecture rules
- [docs/PRD.md](docs/PRD.md) — Product Requirements Document
- [docs/TECH_DESIGN.md](docs/TECH_DESIGN.md) — Technical design (as built + production plan)
- [docs/TASKS.md](docs/TASKS.md) — Task breakdown and status
- [docs/progress.md](docs/progress.md) — Progress tracking
- [docs/REVIEW-CHECKLIST.md](docs/REVIEW-CHECKLIST.md) — Code review checklist
- [docs/SECURITY.md](docs/SECURITY.md) — Security policy

Skills and references used: `flutter-enterprise/` (clean architecture) and `flutter-ui-ux/` (clean minimal UI).

---

Built with Flutter · Clean Architecture · Bloc/Cubit · Clean Minimal UI
