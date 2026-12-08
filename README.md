# Mobile Wallet App

A **simulated digital wallet and payment system** — Flutter client, Go backend,
PostgreSQL. Built as a semester project in the FinTech / digital payments domain,
in the spirit of [NayaPay](https://www.nayapay.com/) and
[SadaPay](https://sadasadpay.com/).

> ⚠️ **This is a simulated environment.** All balances are fake PKR. No real
> money moves, no real bank, Raast, Visa or Mastercard is ever contacted, and no
> real financial data is collected. The disclosure is enforced in-app by
> `FR-DSCL-01`.

---

## Documentation

| Document | Purpose |
| --- | --- |
| [`docs/PRD.md`](docs/PRD.md) | Product requirements — goals, personas, features, milestones, risks |
| [`docs/SRS.md`](docs/SRS.md) | Software requirements — IEEE 830 structure, `FR-*` / `NFR-*` IDs, use cases, acceptance criteria, error codes |
| [`docs/Mobile Wallet Research.md`](docs/Mobile%20Wallet%20Research.md) | Original research and technical planning |
| [`README.md`](README.md) | This file — architecture and how to run it |

Every requirement carries a stable identifier (`FR-TRF-04`, `NFR-SEC-01`, …) so
code, tests and review can be traced back to it. See **SRS Appendix B** for the
traceability matrix.

---

## Architecture

The client follows **Clean Architecture** — the Dependency Rule: *source-code
dependencies point inward only.* Inner layers know nothing about outer layers.

```
┌──────────────────────────────────────────────────────────────────┐
│  presentation/   Screens · Widgets · ChangeNotifier ViewModels   │  ← Flutter
├──────────────────────────────────────────────────────────────────┤
│          ▼ depends on (use cases only)                          │
├──────────────────────────────────────────────────────────────────┤
│  domain/         Entities · Use Cases · Repository contracts     │  ← pure Dart
├──────────────────────────────────────────────────────────────────┤
│          ▲ implemented by                                        │
├──────────────────────────────────────────────────────────────────┤
│  data/           Models · Data sources · Repository impls        │  ← dio / storage
└──────────────────────────────────────────────────────────────────┘
```

| Layer | Contains | May import |
| --- | --- | --- |
| **Domain** | Entities, use cases, repository interfaces | Nothing external — no `package:flutter/`, no HTTP, no storage |
| **Data** | Models, remote/local data sources, repository implementations | Domain, `core/` |
| **Presentation** | Screens, widgets, `ChangeNotifier` ViewModels | Domain use cases, `core/` |

State management is **`Provider` + `ChangeNotifier`** (MVVM), dependency
injection is **`GetIt`**, navigation is **`go_router`**.

> **Why not Riverpod?** The original research doc suggested `flutter_riverpod`,
> but the mandated architecture reference
> ([Flutter Clean Architecture — Moeen Ahmad](https://www.itsmoeenahmad.com/blogs/flutter-clean-architecture))
> specifies Provider + GetIt. The blog is authoritative here; this is a
> presentation-layer choice and does not affect the layering. Recorded as
> **ADR-01** in SRS Appendix C.

**This is enforced, not just documented** — `test/architecture/domain_purity_test.dart`
fails the build if a domain file imports Flutter, or if presentation reaches
past the domain into `data/` (acceptance criterion `AC-07`).

### Project structure

```text
lib/
├── main.dart                     # bootstrap: DI → restore session → runApp
├── app/
│   ├── app.dart                  # root widget, seeds ResponsiveConfig
│   ├── router.dart               # go_router + session redirect guard
│   ├── routes.dart               # every path constant
│   └── injection_container.dart  # GetIt wiring (core → features)
│
├── core/                         # shared, feature-agnostic
│   ├── config/                   #   responsive scaling engine
│   ├── extensions/               #   16.w / 24.h / 14.sp helpers
│   ├── error/                    #   Failure + typed exceptions
│   ├── network/                  #   dio client, endpoints, auth interceptor
│   ├── services/                 #   secure storage, logger
│   ├── theme/                    #   colour tokens + ThemeData
│   ├── usecases/                 #   UseCase<T, Params> base
│   ├── utils/                    #   Money (integer paisa)
│   └── widgets/                  #   buttons, fields, state views, banner
│
└── features/                     # self-contained vertical slices
    ├── auth/
    │   ├── auth_di.dart          #   feature-local registrations
    │   ├── domain/               #   entities · use cases · repo contract
    │   ├── data/                 #   models · data sources · repo impl
    │   └── presentation/         #   providers · screens · widgets
    └── wallet/                   #   same four-part layout
```

Features never import each other. Shared code goes in `core/` — a violation of
this rule is what turned a cross-feature call into a `core/network/` helper
during development, and the architecture test now guards against it.

### Key rules

1. **The client never computes or mutates a balance.** Balances are derived
   from the double-entry ledger server-side (`FR-WAL-03`).
2. **Money is integer paisa**, never `double` (`DC-03`). `core/utils/money.dart`
   is the only place that formats or parses it.
3. **Ledger rows are append-only**; corrections are compensating entries
   (`FR-FIN-02`).
4. **Every money-moving call carries an idempotency key** so a client retry can
   never double-post (`FR-TRF-05`).
5. **Repository implementations catch every exception** and return a typed
   `Failure`; domain code never sees an exception (`SI-07`).
6. **No raw pixels or colours in widgets** — use `.h` / `.w` / `.sp` / `.r`
   and the theme tokens (`SI-08`).

---

## Getting started

### Prerequisites

- Flutter 3.x (Dart 3.x) — `flutter doctor`
- The Go backend + PostgreSQL from the companion repo (see SRS §2.1)

### Run

```sh
flutter pub get
flutter run
```

Point the client at a backend with `--dart-define`:

```sh
# Android emulator (10.0.2.2 is the host loopback alias)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1

# iOS simulator / desktop
flutter run --dart-define=API_BASE_URL=http://localhost:8080/api/v1

# Physical device (your machine's LAN IP)
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080/api/v1
```

The default is `http://localhost:8080/api/v1`.

### Verify

```sh
flutter analyze     # must report: No issues found
flutter test        # 17 tests, including the architecture contract
```

---

## What's implemented

| Feature | Status | Requirements |
| --- | --- | --- |
| Clean Architecture scaffold | ✅ Complete | `SI-01`…`SI-11` |
| Responsive scaling engine | ✅ Complete | `UI-09`, `UI-10` |
| Theme + design tokens | ✅ Complete | `SI-08` |
| Session (secure storage, refresh rotation) | ✅ Complete | `FR-AUTH-09`, `NFR-SEC-03` |
| Registration · login · OTP · logout | ✅ Complete | `FR-AUTH-01`…`04` |
| Wallet dashboard | ✅ Complete | `FR-WAL-01`…`06` |
| Recipient lookup | ✅ Complete | `FR-TRF-02` |
| Simulated-environment disclosure | ✅ Complete | `FR-DSCL-01` |
| Transfer flow (9 steps) | 🚧 Specified, not built | `FR-TRF-01`…`11` |
| Deposits / withdrawals | 🚧 Specified, not built | `FR-DEP-*`, `FR-WDR-*` |
| Transaction history & receipts | 🚧 Specified, not built | `FR-TXN-*` |
| Virtual cards | 🚧 Specified, not built | `FR-CRD-*` |
| QR payments | 🚧 Specified, not built | `FR-QR-*` |
| Notifications | 🚧 Specified, not built | `FR-NTF-*` |
| Admin dashboard | 🚧 Specified, not built | `FR-ADM-*` |

Routes for unimplemented slices render an explicit placeholder naming the
requirement they will satisfy — so scaffolding is never mistaken for omission.

---

## Roadmap

Mirrors the phases in the PRD (§8). The guiding principle:

> **Build the financial engine first, verify its correctness, then connect the
> mobile application.** A payment system is not successful because money appears
> to move between two screens — it is successful when every transaction is
> recorded correctly, balances stay consistent, failures are handled safely, and
> the system recovers without losing financial records.

1. **Research & planning** — this PRD + SRS ✅
2. **Backend foundation** — Go, PostgreSQL, migrations, JWT auth
3. **Financial engine** — wallets, double-entry ledger, transfers, idempotency
4. **Banking simulation** — mock bank, deposits, withdrawals, failure injection
5. **Flutter application** — auth ✅, wallet ✅, transfer, history
6. **Advanced features** — QR, cards, notifications, receipts, admin
7. **Testing & documentation** — concurrency suite, reconciliation, demo prep

---

## Tech stack

| Layer | Choice |
| --- | --- |
| Mobile | Flutter · Dart 3 |
| State / DI | `provider` · `get_it` |
| Networking | `dio` (auth interceptor with refresh-and-replay) |
| Navigation | `go_router` |
| Functional | `dartz` (`Either<Failure, T>`) |
| Secure storage | `flutter_secure_storage` (Keychain / Keystore) |
| Domain equality | `equatable` |
| Backend | Go · Chi · PostgreSQL · sqlc · gRPC · NATS JetStream · Redis |
| Auth | JWT · Argon2id |

---

## Testing

```sh
flutter test
```

| Suite | Covers |
| --- | --- |
| `test/core/money_test.dart` | Paisa formatting, parsing, sub-paisa rejection |
| `test/features/domain_entities_test.dart` | Wallet sendability, limits, entity equality |
| `test/architecture/domain_purity_test.dart` | **Dependency Rule** — fails on layer violations |

The architecture suite is the important one: it converts a convention into a
gate. Planned suites (per SRS §4.1) include backend concurrency tests proving
that two simultaneous PKR 4,000 transfers against a PKR 5,000 balance produce
exactly one success and never a negative balance.

---

## Licence

University semester project — not licensed for production use.
