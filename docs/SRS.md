# Software Requirements Specification (SRS)

## Digital Wallet & Payment System — `mobile-wallet-app`

| Field | Value |
| --- | --- |
| **Document version** | 1.0 |
| **Status** | Approved for development |
| **Date** | 2026-12-08 |
| **Standard** | IEEE 830-1998 structure |
| **Companion document** | [`PRD.md`](./PRD.md) |
| **Primary source** | [`Mobile Wallet Research.md`](./Mobile%20Wallet%20Research.md) |

---

# 1. Introduction

### 1.1 Purpose

This document specifies the software requirements for a digital wallet and payment system
comprising a **Flutter mobile client** and a **Go backend with PostgreSQL storage**.

It is written to be **verifiable**: every requirement carries a stable identifier so it can
be traced to a test case (Appendix B) and demonstrated during acceptance.

Intended readers: developers, testers, and the university evaluation panel.

### 1.2 Scope

The system provides:

- User registration, authentication, OTP verification, and session management.
- Per-user PKR digital wallets with balances derived from a double-entry ledger.
- Peer-to-peer money transfers with atomicity, idempotency, and concurrency safety.
- Simulated deposits and withdrawals through mock banking providers.
- Transaction history, filtering, search, and receipts.
- Simulated virtual debit cards and QR-based payments.
- In-app notifications and an administrative dashboard.
- A simulated external-provider layer capable of injecting realistic failures.

**Excluded from scope:** real funds movement, real card issuance, real Raast/bank
integration, KYC/AML, merchant acquiring, multi-currency, and store distribution.
See PRD §2.2 for the complete non-goal list.

### 1.3 Definitions, Acronyms, Abbreviations

| Term | Definition |
| --- | --- |
| **Ledger** | The immutable, append-only record of every financial movement. |
| **Double-entry** | Accounting rule: every transaction has equal total debits and credits. |
| **Debit / Credit** | The two sides of a ledger entry. In this system, wallet liabilities are credited to increase and debited to decrease. |
| **Minor unit (paisa)** | 1 PKR = 100 paisa. All money is stored as an integer count of paisa. |
| **Idempotency key** | Client-supplied unique token making a retried request safe to execute once. |
| **Atomicity** | All parts of a transaction commit together, or none do. |
| **JWT** | JSON Web Token (access + refresh). |
| **OTP** | One-time password for phone verification. |
| **PIN** | 6-digit transaction authorisation code, distinct from the login password. |
| **Mock Provider** | Simulated external banking/card/payment service. |
| **Raast** | Pakistan's instant payment system — *simulated* here, no real integration. |
| **MVVM** | Model–View–ViewModel presentation pattern used in the Flutter client. |

### 1.4 References

1. `Mobile Wallet Research.md` — project research and technical planning (this repo).
2. `PRD.md` — Product Requirements Document.
3. Moeen Ahmad, *Flutter Clean Architecture: The Ultimate Guide to Building Production-Ready Apps* — https://www.itsmoeenahmad.com/blogs/flutter-clean-architecture
4. Go Microservices Payments System – CodeWise — https://youtu.be/AVy0hy4qSnQ
5. IEEE 830-1998, *IEEE Recommended Practice for Software Requirements Specifications*.
6. PostgreSQL Documentation — https://www.postgresql.org/docs/
7. sqlc Documentation — https://sqlc.dev/

### 1.5 Overview

§2 describes the overall system. §3 specifies requirements: external interfaces (3.1),
functional (3.2), non-functional (3.3), data (3.4), and use cases (3.5). §4 defines the
acceptance and verification strategy. Appendices hold traceability and error codes.

---

# 2. Overall Description

### 2.1 Product Perspective

The system is a **new, self-contained product** with three tiers:

```
┌──────────────────────────────────────────────────────────────┐
│  Flutter Client (Android / iOS)                             │
│  Presentation → Domain ← Data          Clean Architecture   │
└───────────────────────────┬──────────────────────────────────┘
                            │ HTTPS / JSON (JWT)
┌───────────────────────────▼──────────────────────────────────┐
│  Go Backend                                                  │
│  API Gateway → [Auth | Wallet | Ledger | Transfer |          │
│                 Banking Simulation | Notification]           │
└───────────────────────────┬──────────────────────────────────┘
                            │ pgx / sqlc
┌───────────────────────────▼──────────────────────────────────┐
│  PostgreSQL   +   Redis (cache)   +   NATS JetStream (events)│
└──────────────────────────────────────────────────────────────┘
```

**Architectural invariant (non-negotiable):**

> The Flutter client **never** directly modifies a wallet balance or creates a ledger
> entry. All financial operations pass through the Go backend. The client is a
> rendering and input surface, not a financial authority.

### 2.2 Product Functions (summary)

| Area | Functions |
| --- | --- |
| Identity | Register, login, OTP verify, refresh, logout, password change/reset, profile, transaction PIN |
| Wallet | Auto-create, balance display, status, limits, account info |
| Movement | P2P transfer, deposit, withdrawal, QR payment, card payment |
| Records | History, detail, filter, search, receipts |
| Cards | Issue, mask, freeze, limits, card history |
| Comms | In-app notifications, event publication, push |
| Admin | Metrics, user management, transaction inspection, audit logs, provider controls |
| Simulation | Mock bank, mock Raast, mock card processor, failure injection |

### 2.3 User Classes & Characteristics

| Class | Characteristics | Frequency |
| --- | --- | --- |
| **Guest** | New user; needs clear registration and OTP guidance. Low tolerance for ambiguity. | Once |
| **Authenticated user** | Comfortable with mobile finance apps; expects instant, correct feedback and legible receipts. | Daily |
| **Administrator** | Technical operator; needs dense, accurate monitoring data and drill-down to ledger entries. | Ad hoc |
| **Evaluator** | Reviews correctness, architecture, and tests; will attempt invalid and concurrent operations deliberately. | At review |

### 2.4 Operating Environment

| Layer | Environment |
| --- | --- |
| Client OS | Android 8.0+ (API 26+), iOS 12.0+ |
| Client framework | Flutter 3.x / Dart 3.x |
| Camera | Required for QR scanning (permission-gated) |
| Server OS | Linux (Docker containerised) |
| Server runtime | Go 1.22+ |
| Database | PostgreSQL 16+ |
| Cache / Events | Redis 7+, NATS JetStream (optional in v1 — see PRD Q4) |
| Network | HTTP/1.1 + JSON over TLS; gRPC for internal service calls (v2) |

### 2.5 Design & Implementation Constraints

| ID | Constraint |
| --- | --- |
| **DC-01** | Backend in **Go**; mobile client in **Flutter/Dart** (university requirement). |
| **DC-02** | **PostgreSQL** is the system of record. |
| **DC-03** | All monetary values stored as **integer paisa**; floating-point arithmetic for money is prohibited. |
| **DC-04** | Ledger rows are **immutable** — never UPDATE or DELETE for correction; use reversal/compensating entries. |
| **DC-05** | Flutter client follows **Clean Architecture** (Domain / Data / Presentation) with the Dependency Rule — see §3.1.4. |
| **DC-06** | Feature-first folder organisation; no cross-feature imports. |
| **DC-07** | Secrets (JWT, DB credentials) supplied via environment variables; never committed to Git. |
| **DC-08** | Passwords hashed with **Argon2id**. |
| **DC-09** | API documented via Swagger/OpenAPI. |
| **DC-10** | PKR is the only supported currency. |
| **DC-11** | The application must display that it is a simulated environment (see `FR-DSCL-01`). |

### 2.6 Assumptions & Dependencies

- **A1** All money is simulated; no regulatory obligations apply.
- **A2** The backend is the single source of truth for all balances and limits.
- **A3** OTP delivery is simulated in-app for the demonstration build (PRD Q5).
- **A4** A single Go deployment with modular internals satisfies v1; service extraction
  may occur later without breaking the published API contract.
- **D1** Docker available for local infrastructure.
- **D2** Network connectivity between client and backend on the same host/LAN during demo.

---

# 3. Specific Requirements

## 3.1 External Interface Requirements

### 3.1.1 User Interface

| ID | Requirement |
| --- | --- |
| **UI-01** | The app SHALL present a persistent, non-dismissible banner identifying the environment as simulated. |
| **UI-02** | Money values SHALL be formatted as `PKR 10,000.00` with thousands separators. |
| **UI-03** | The wallet dashboard SHALL show available balance, wallet status, and primary actions (Send, Add, Withdraw, Scan) above the fold. |
| **UI-04** | Every money-moving screen SHALL show a confirmation summary before PIN entry: recipient, amount, fee (PKR 0.00), resulting balance. |
| **UI-05** | All loading, empty, and error states SHALL be explicitly designed; SHALL NOT default to a blank screen or spinner with no message. |
| **UI-06** | Errors SHALL be typed and actionable (e.g. *"Insufficient funds — you have PKR 1,000.00 available"*), never a generic failure string. |
| **UI-07** | Card numbers SHALL be masked as `**** **** **** 4212`; full PAN SHALL never be rendered. |
| **UI-08** | Sensitive screens (transfer, PIN entry) SHALL disable screenshots where the platform permits. |
| **UI-09** | Layout SHALL adapt to phone and tablet widths and to orientation changes without clipping or overflow. |
| **UI-10** | The app SHALL remain usable with system font scaling up to 200%. |

### 3.1.2 Application Programming Interface

Base URL: `https://<host>/api/v1`

**Conventions**

- All responses JSON. Success: `{ "data": ... }`. Failure: `{ "error": { "code", "message", "details?" } }`.
- Auth: `Authorization: Bearer <access_token>` (except auth endpoints).
- Money-moving endpoints MUST accept an `Idempotency-Key` header.
- All endpoints MUST be documented in OpenAPI 3.

**Endpoint inventory**

| Method | Path | Purpose | Auth |
| --- | --- | --- | --- |
| POST | `/auth/register` | Create account (also issues OTP) | — |
| POST | `/auth/otp/request` | Send/resend phone OTP | — |
| POST | `/auth/otp/verify` | Verify phone OTP | — |
| POST | `/auth/login` | Obtain tokens | — |
| POST | `/auth/refresh` | Rotate refresh token | refresh |
| POST | `/auth/logout` | Invalidate session | JWT |
| POST | `/auth/password/forgot` | Start reset | — |
| POST | `/auth/password/reset` | Complete reset | — |
| POST | `/auth/password/change` | Change password | JWT |
| POST | `/auth/pin/set` | Set transaction PIN | JWT |
| POST | `/auth/pin/validate` | Validate transaction PIN | JWT |
| GET | `/me` | Profile | JWT |
| PATCH | `/me` | Update profile | JWT |
| GET | `/wallet` | Wallet detail + balance | JWT |
| GET | `/wallet/limits` | Daily/monthly limits | JWT |
| GET | `/wallet/lookup?phone= \| ref=` | Resolve recipient preview | JWT |
| POST | `/transfers` | Execute P2P transfer | JWT + PIN |
| GET | `/transfers/:id` | Transfer detail | JWT |
| POST | `/deposits` | Initiate deposit | JWT |
| GET | `/deposits/:id` | Deposit status | JWT |
| POST | `/withdrawals` | Initiate withdrawal | JWT + PIN |
| GET | `/withdrawals/:id` | Withdrawal status | JWT |
| GET | `/transactions` | History (filter/search/paginate) | JWT |
| GET | `/transactions/:ref` | Detail by reference | JWT |
| GET | `/transactions/:ref/receipt` | Receipt payload | JWT |
| GET/POST | `/cards` | List / issue virtual card | JWT |
| PATCH | `/cards/:id` | Freeze, unfreeze, set limit | JWT |
| POST | `/cards/:id/pay` | Simulate card payment | JWT + PIN |
| GET | `/cards/:id/transactions` | Card history | JWT |
| GET | `/qr` | Personal payment QR payload | JWT |
| POST | `/qr/scan` | Resolve scanned payload | JWT |
| GET | `/notifications` | List notifications | JWT |
| POST | `/notifications/:id/read` | Mark read | JWT |
| GET | `/admin/metrics` | Dashboard aggregates | admin |
| GET | `/admin/users` | User list | admin |
| POST | `/admin/users/:id/suspend` | Suspend/unsuspend | admin |
| GET | `/admin/transactions/:id` | Transaction + ledger drill-down | admin |
| GET | `/admin/audit-logs` | Audit log | admin |
| POST | `/admin/simulation/:scenario` | Inject provider scenario | admin |

### 3.1.3 Hardware Interfaces

| ID | Requirement |
| --- | --- |
| **HW-01** | Camera SHALL be used for QR scanning; a permission rationale MUST be shown before the system prompt. |
| **HW-02** | Biometric sensor MAY be used for session unlock (`local_auth`); SHALL degrade to PIN if unavailable. |

### 3.1.4 Software Interfaces — Flutter Clean Architecture

The client SHALL follow Clean Architecture as specified in the referenced blog, subject to
the **Dependency Rule**: *source-code dependencies point inward only.*

| Layer | Contents | May import |
| --- | --- | --- |
| **Domain** (innermost) | Entities, Use Cases, Repository interfaces. **Pure Dart.** | Nothing external — no `flutter/material.dart`, no HTTP, no storage. |
| **Data** | Models, remote/local data sources, Repository implementations. | Domain, core services |
| **Presentation** (outermost) | Screens, widgets, `ChangeNotifier` ViewModels, providers. | Domain (use cases), core |

**Additional constraints**

| ID | Requirement |
| --- | --- |
| **SI-01** | A domain file importing `package:flutter/...` or `../data/...` SHALL fail code review. |
| **SI-02** | State management SHALL use `ChangeNotifier` + `Provider`; DI SHALL use `GetIt`. |
| **SI-03** | Each feature SHALL own a `<feature>_di.dart` registration file. |
| **SI-04** | `ChangeNotifier`s SHALL be registered as **factories** so ViewModels are disposed on navigation. |
| **SI-05** | HTTP client SHALL be `dio` with interceptors handling auth headers, error mapping, and token refresh. |
| **SI-06** | Tokens SHALL be stored via `flutter_secure_storage` (Keychain / Keystore), never `SharedPreferences`. |
| **SI-07** | Every remote call SHALL be wrapped in try/catch inside the repository, converting transport errors into typed failures. |
| **SI-08** | Widgets SHALL NOT hardcode pixel values or raw colours; use responsive extensions (`.h`, `.w`, `.sp`, `.r`) and theme tokens. |
| **SI-09** | Navigation SHALL use `go_router`. |
| **SI-10** | QR scanning SHALL use `mobile_scanner`. |
| **SI-11** | Money values SHALL be passed as integer paisa (`int`) end to end; format only at the presentation edge. |

---

## 3.2 Functional Requirements

Priority: **M** = Must (v1), **S** = Should, **C** = Could, **W** = Won't.

### 3.2.1 Authentication — `FR-AUTH-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-AUTH-01` | The system SHALL create an account from name, email, and phone number. Email and phone SHALL each be unique. | M |
| `FR-AUTH-02` | The system SHALL authenticate a user with email + password and issue a short-lived access token and a long-lived refresh token. | M |
| `FR-AUTH-03` | The system SHALL require OTP verification of the phone number before activating the wallet. OTP SHALL expire after 5 minutes and allow 5 attempts. | M |
| `FR-AUTH-04` | The system SHALL invalidate the session on logout, server-side. | M |
| `FR-AUTH-05` | The system SHALL permit password change only when the current password is supplied. | M |
| `FR-AUTH-06` | The system SHALL support password reset via a time-limited, single-use token. | S |
| `FR-AUTH-07` | The system SHALL allow the user to view and edit profile fields (display name, avatar, contact details). | S |
| `FR-AUTH-08` | The system SHALL require a 6-digit transaction PIN for every money-moving operation. The PIN SHALL be hashed separately from the password. | M |
| `FR-AUTH-09` | The system SHALL rotate refresh tokens on use and SHALL invalidate the entire token family if a revoked token is replayed. | M |
| `FR-AUTH-10` | The client MAY offer biometric unlock of a stored session. | C |
| `FR-AUTH-11` | Passwords SHALL be hashed with Argon2id with per-user salt. Plaintext passwords SHALL never be stored or logged. | M |
| `FR-AUTH-12` | Login SHALL be rate-limited and SHALL return a uniform error for unknown email vs. wrong password (no account enumeration). | M |

### 3.2.2 Wallet — `FR-WAL-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-WAL-01` | The system SHALL create exactly one wallet per verified user, automatically. | M |
| `FR-WAL-02` | Each wallet SHALL expose a unique internal ID and a unique human-readable account reference. | M |
| `FR-WAL-03` | The reported balance SHALL be computed from ledger entries: `SUM(credits) − SUM(debits)`. A stored mutable balance column SHALL NOT be the source of truth. | M |
| `FR-WAL-04` | Each wallet SHALL have a status: `active`, `suspended`, `frozen`. Only `active` permits outbound movement. | M |
| `FR-WAL-05` | The system SHALL enforce configurable daily and monthly transaction limits. | S |
| `FR-WAL-06` | The system SHALL expose account information (holder name, wallet ID/reference, status, currency). | M |
| `FR-WAL-07` | An administrator MAY suspend a wallet, blocking outbound movement while preserving inbound and history. | S |
| `FR-WAL-08` | Balance queries SHALL NOT require a full table scan; an appropriate index SHALL exist. | M |

### 3.2.3 Transfers — `FR-TRF-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-TRF-01` | The system SHALL transfer funds between registered users by phone number or wallet reference. | M |
| `FR-TRF-02` | The system SHALL return a recipient preview (display name + masked wallet reference) BEFORE the transfer is committed. | M |
| `FR-TRF-03` | The system SHALL require a valid transaction PIN before executing any transfer. | M |
| `FR-TRF-04` | The system SHALL execute both ledger legs within a single database transaction. Partial application SHALL be impossible. | M |
| `FR-TRF-05` | The system SHALL reject a duplicate request bearing a previously seen `Idempotency-Key`, returning the original result rather than re-executing. | M |
| `FR-TRF-06` | The system SHALL reject a transfer exceeding available balance with `INSUFFICIENT_FUNDS`, before any ledger write. | M |
| `FR-TRF-07` | The system SHALL reject self-transfers with `SELF_TRANSFER`. | M |
| `FR-TRF-08` | The system SHALL generate a unique, immutable transaction reference for every attempt (success or failure). | M |
| `FR-TRF-09` | The system SHALL produce a receipt containing reference, timestamp, parties, amount, and resulting balances. | S |
| `FR-TRF-10` | The system SHALL record the outcome (success/failure + reason) of every attempt for audit. | M |
| `FR-TRF-11` | The system SHALL NOT permit a wallet balance to become negative under any input. | M |

> **Concurrency acceptance (mandatory):** given a balance of 5,000 paisa and two
> simultaneous 4,000-paisa transfer requests, exactly one SHALL succeed, the other SHALL
> fail with `INSUFFICIENT_FUNDS`, the final balance SHALL be 1,000 paisa, and exactly one
> ledger transaction SHALL exist.

### 3.2.4 Deposits — `FR-DEP-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-DEP-01` | The system SHALL accept a deposit request from a simulated bank account or test top-up. | M |
| `FR-DEP-02` | The mock provider SHALL approve or reject each deposit. | M |
| `FR-DEP-03` | A rejected deposit SHALL credit nothing and leave no partial state. | M |
| `FR-DEP-04` | The system SHALL support asynchronous confirmation with an observable `pending → success/failed` transition. | S |
| `FR-DEP-05` | The system SHALL process a duplicated provider webhook exactly once. | M |
| `FR-DEP-06` | Deposits SHALL generate corresponding balanced ledger entries. | M |

### 3.2.5 Withdrawals — `FR-WDR-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-WDR-01` | The system SHALL withdraw funds to a linked simulated bank account. | M |
| `FR-WDR-02` | The system SHALL validate available balance before debiting. | M |
| `FR-WDR-03` | On provider rejection or timeout, the system SHALL NOT leave the wallet debited without a corresponding credit. | M |
| `FR-WDR-04` | The system SHALL enforce withdrawal limits per day/month. | S |

### 3.2.6 Transactions & Receipts — `FR-TXN-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-TXN-01` | The system SHALL list a user's transactions, newest first. | M |
| `FR-TXN-02` | The system SHALL return full detail for a single transaction. | M |
| `FR-TXN-03` | The system SHALL filter by date range. | M |
| `FR-TXN-04` | The system SHALL search by exact transaction reference. | M |
| `FR-TXN-05` | Each item SHALL indicate direction: incoming or outgoing. | M |
| `FR-TXN-06` | Each item SHALL show status: `pending`, `success`, `failed`. | M |
| `FR-TXN-07` | The system SHALL generate a shareable/downloadable receipt. | S |
| `FR-TXN-08` | History SHALL be paginated (cursor-based) and remain performant at 10,000+ rows. | M |
| `FR-TXN-09` | Users SHALL only ever see their own transactions; cross-user access SHALL return `FORBIDDEN`. | M |

### 3.2.7 Virtual Cards — `FR-CRD-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-CRD-01` | The system SHALL issue a simulated virtual debit card bound to the wallet. | S |
| `FR-CRD-02` | The client SHALL display only the last 4 digits; full PAN SHALL never leave the server in a rendered form. | M |
| `FR-CRD-03` | The system SHALL support freeze and unfreeze. A frozen card SHALL decline payments. | S |
| `FR-CRD-04` | The system SHALL enforce a configurable per-card spending limit. | S |
| `FR-CRD-05` | The system SHALL simulate an online card payment, debiting the wallet only on provider approval. | S |
| `FR-CRD-06` | The system SHALL expose per-card transaction history. | S |
| `FR-CRD-07` | Card data SHALL be generated test data only. | M |

### 3.2.8 QR Payments — `FR-QR-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-QR-01` | The system SHALL generate a personal payment QR payload for the user. | S |
| `FR-QR-02` | The client SHALL scan a QR using the device camera. | S |
| `FR-QR-03` | The system SHALL resolve a scanned payload to recipient details for confirmation. | S |
| `FR-QR-04` | The system SHALL complete payment after amount entry and confirmation. | S |
| `FR-QR-05` | The QR payload SHALL contain only an opaque, non-reversible reference. It SHALL NOT contain wallet numbers, tokens, balances, or PII. | M |
| `FR-QR-06` | A QR payload SHALL expire or be single-use where it encodes a specific payment request. | S |

### 3.2.9 Notifications — `FR-NTF-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-NTF-01` | The system SHALL maintain an in-app notification list per user. | S |
| `FR-NTF-02` | The system SHALL notify on: transfer sent, transfer received, failed transaction, deposit, withdrawal, card activity, account events. | S |
| `FR-NTF-03` | The system SHALL publish transaction events for asynchronous consumption. | S |
| `FR-NTF-04` | The system MAY deliver push notifications. | C |
| `FR-NTF-05` | The system MAY allow per-type notification preferences. | C |
| `FR-NTF-06` | Notification content SHALL NOT contain secrets, full card numbers, or tokens. | M |

### 3.2.10 Administration — `FR-ADM-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-ADM-01` | The dashboard SHALL report total registered users and active/suspended wallets. | S |
| `FR-ADM-02` | The dashboard SHALL report aggregate deposits, withdrawals, transfers, successes, and failures. | S |
| `FR-ADM-03` | The dashboard SHALL show a recent financial activity feed. | S |
| `FR-ADM-04` | Administrators SHALL view and suspend/unsuspend user accounts. | S |
| `FR-ADM-05` | Administrators SHALL drill down from a transaction to its ledger entries. | S |
| `FR-ADM-06` | The system SHALL record and expose an audit log of administrative actions. | S |
| `FR-ADM-07` | Administrators MAY inject simulation scenarios (force reject, delay, downtime). | C |
| `FR-ADM-08` | **Administrators SHALL NOT directly modify balances or ledger rows. Any adjustment SHALL create an auditable compensating financial transaction.** | M |
| `FR-ADM-09` | All admin endpoints SHALL require the `admin` role; a normal user SHALL receive `FORBIDDEN`. | M |

### 3.2.11 Simulation — `FR-SIM-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-SIM-01` | Mock Bank SHALL support account creation, balance simulation, deposit/withdrawal requests, approval, rejection, and status queries. | M |
| `FR-SIM-02` | Mock Raast SHALL support IBAN lookup, recipient verification, payment initiation/confirmation, and failure responses. | S |
| `FR-SIM-03` | Mock Card Processor SHALL support authorization, approval, rejection, limits, freezing, and records. | S |
| `FR-SIM-04` | The simulator SHALL be able to inject: success, rejection, insufficient funds, delayed response, provider downtime, duplicate webhook, and payment timeout. | M |
| `FR-SIM-05` | Simulation state SHALL be inspectable and resettable between demonstrations. | S |

### 3.2.12 Disclosure — `FR-DSCL-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-DSCL-01` | The application SHALL display, persistently and prominently, that it is a simulated financial environment using fake money. | M |
| `FR-DSCL-02` | The disclosure SHALL be visible on the dashboard and on every receipt. | M |

### 3.2.13 Financial Integrity — `FR-FIN-*`

| ID | Requirement | Pri |
| --- | --- | --- |
| `FR-FIN-01` | Every financial transaction SHALL have `SUM(debits) == SUM(credits)`. | M |
| `FR-FIN-02` | Ledger rows SHALL be append-only. Correction SHALL be by reversal/compensating entry only. | M |
| `FR-FIN-03` | All money SHALL be stored as integer paisa. `float`/`double` SHALL NOT be used for monetary storage or arithmetic. | M |
| `FR-FIN-04` | Money-moving operations SHALL run inside database transactions with appropriate isolation and row locking. | M |
| `FR-FIN-05` | The system SHALL provide a reconciliation routine verifying ledger integrity and balance agreement. | M |
| `FR-FIN-06` | The system SHALL be resilient to backend restart without loss or duplication of financial records. | M |

---

## 3.3 Non-Functional Requirements

### 3.3.1 Performance — `NFR-PERF`

| ID | Requirement | Target |
| --- | --- | --- |
| `NFR-PERF-01` | Transfer API latency (p95, local) | < 500 ms |
| `NFR-PERF-02` | Balance read latency (p95) | < 200 ms |
| `NFR-PERF-03` | History page first-20 load (p95) | < 400 ms |
| `NFR-PERF-04` | App cold start to interactive | < 3 s |
| `NFR-PERF-05` | Sustained concurrency | ≥ 50 concurrent transfer requests without correctness loss |
| `NFR-PERF-06` | Balance lookup SHALL NOT degrade linearly with ledger size (indexed). | — |

### 3.3.2 Security — `NFR-SEC`

| ID | Requirement |
| --- | --- |
| `NFR-SEC-01` | Passwords hashed with Argon2id; PINs hashed with a separate salt and domain. |
| `NFR-SEC-02` | JWT secrets and DB credentials supplied via environment variables only. |
| `NFR-SEC-03` | Refresh tokens stored securely on device (Keychain/Keystore) and rotated on use. |
| `NFR-SEC-04` | Users SHALL access only their own data; object-level authorization enforced server-side. |
| `NFR-SEC-05` | Admin endpoints SHALL enforce role checks. |
| `NFR-SEC-06` | All financial endpoints SHALL validate input (type, range, sign, length). |
| `NFR-SEC-07` | Money-moving endpoints SHALL require idempotency protection. |
| `NFR-SEC-08` | Secrets, tokens, PANs, and passwords SHALL NOT appear in logs. |
| `NFR-SEC-09` | API SHALL apply rate limiting per IP and per account. |
| `NFR-SEC-10` | Database credentials SHALL NOT be committed to Git. |
| `NFR-SEC-11` | Transport SHALL use TLS in any non-local environment. |
| `NFR-SEC-12` | Sensitive operations SHALL be recorded in the audit log. |

### 3.3.3 Reliability — `NFR-REL`

| ID | Requirement | Target |
| --- | --- | --- |
| `NFR-REL-01` | Financial data loss on backend restart | 0 records |
| `NFR-REL-02` | Duplicate payments caused by client retry | 0 |
| `NFR-REL-03` | Partial application of a transfer | Impossible by construction |
| `NFR-REL-04` | Ledger reconciliation failures | 0 |
| `NFR-REL-05` | System SHALL recover from provider timeout without manual intervention. | — |
| `NFR-REL-06` | Failed operations SHALL surface a typed, retryable/terminal classification to the client. | — |

### 3.3.4 Usability — `NFR-USAB`

| ID | Requirement |
| --- | --- |
| `NFR-USAB-01` | A first-time user SHALL complete registration and first deposit without assistance. |
| `NFR-USAB-02` | Core transfer SHALL be completable in ≤ 5 screens. |
| `NFR-USAB-03` | Every error SHALL state what happened and what to do next. |
| `NFR-USAB-04` | The app SHALL support text scaling to 200% without clipped or overlapping content. |
| `NFR-USAB-05` | Contrast SHALL meet WCAG AA for all text. |
| `NFR-USAB-06` | Interactive targets SHALL be ≥ 44×44 logical pixels. |

### 3.3.5 Maintainability — `NFR-MAINT`

| ID | Requirement |
| --- | --- |
| `NFR-MAINT-01` | Flutter client SHALL follow Clean Architecture with the Dependency Rule enforced (§3.1.4). |
| `NFR-MAINT-02` | Domain layer SHALL have no Flutter/HTTP/storage dependencies and SHALL be unit-testable in pure Dart. |
| `NFR-MAINT-03` | Features SHALL be independently organised with their own DI registration. |
| `NFR-MAINT-04` | Backend modules SHALL be independently testable with interfaces at module boundaries. |
| `NFR-MAINT-05` | API changes SHALL be reflected in OpenAPI in the same commit. |
| `NFR-MAINT-06` | Database schema changes SHALL be applied via versioned migrations only. |

### 3.3.6 Portability — `NFR-PORT`

| ID | Requirement |
| --- | --- |
| `NFR-PORT-01` | Client SHALL build for Android 8.0+ and iOS 12.0+. |
| `NFR-PORT-02` | Backend SHALL run in Docker on any Linux host. |
| `NFR-PORT-03` | No platform-specific code outside documented platform channels. |

### 3.3.7 Compliance-within-scope — `NFR-COMP`

| ID | Requirement |
| --- | --- |
| `NFR-COMP-01` | The simulated nature of the environment SHALL be disclosed (UI-01, `FR-DSCL-01`). |
| `NFR-COMP-02` | No real personal financial data SHALL be collected or stored. |

---

## 3.4 Data Requirements

### 3.4.1 Data model

| Table | Key columns | Notes |
| --- | --- | --- |
| `users` | id, email (uniq), phone (uniq), password_hash, role, status, created_at | Argon2id hash |
| `profiles` | user_id (FK), full_name, avatar_url, dob | 1:1 with users |
| `wallets` | id, user_id (uniq FK), reference (uniq), currency, status, daily_limit, monthly_limit | No source-of-truth balance column |
| `accounts` | id, wallet_id (FK), type, normal_balance | Ledger accounts |
| `ledger_transactions` | id, reference (uniq), type, occurred_at, idempotency_key (uniq), status | Header of a double-entry posting |
| `ledger_entries` | id, transaction_id (FK), account_id (FK), direction, amount_paisa, created_at | Immutable rows |
| `transfers` | id, sender_wallet, recipient_wallet, amount_paisa, status, reference, pin_verified_at | P2P records |
| `deposits` | id, wallet_id, provider, external_ref (uniq), amount_paisa, status | Simulated inbound |
| `withdrawals` | id, wallet_id, provider, amount_paisa, status | Simulated outbound |
| `payment_methods` | id, user_id, provider, masked_account | Simulated bank accounts |
| `cards` | id, wallet_id, masked_pan, last4, status, limit_paisa, expiry | Test data only |
| `card_transactions` | id, card_id, merchant, amount_paisa, status | Simulated card payments |
| `qr_codes` | id, wallet_id, payload (uniq), kind, expires_at, consumed_at | Opaque reference only |
| `notifications` | id, user_id, type, title, body, read_at, created_at | |
| `refresh_tokens` | id, user_id, family_id, token_hash, revoked_at, expires_at | Rotation + reuse detection |
| `idempotency_keys` | key (PK), user_id, endpoint, response_snapshot, created_at | Duplicate prevention |
| `audit_logs` | id, actor_id, action, entity, before/after, created_at | Admin activity |
| `simulation_events` | id, provider, scenario, payload, processed_at | Mock provider events |

### 3.4.2 Data integrity rules

| ID | Rule |
| --- | --- |
| `DR-01` | All monetary columns are `BIGINT` paisa; `CHECK (amount_paisa > 0)` on movement amounts. |
| `DR-02` | `ledger_entries` are append-only: no `UPDATE`/`DELETE` permitted (enforced by trigger or permission). |
| `DR-03` | Every `ledger_transaction` SHALL satisfy `SUM(debit) = SUM(credit)` (enforced at commit). |
| `DR-04` | Foreign keys on all relational columns; `ON DELETE` behaviour specified per relation. |
| `DR-05` | Unique constraints on: user email, user phone, wallet reference, transaction reference, idempotency key, provider external ref. |
| `DR-06` | Indexes on: `ledger_entries(account_id, created_at)`, `transfers(sender/recipient, created_at)`, `transactions(reference)`, `notifications(user_id, read_at)`. |
| `DR-07` | Timestamps stored in UTC. |
| `DR-08` | Money-moving operations use `READ COMMITTED` or stronger with row-level locking on wallet accounts. |
| `DR-09` | Personally identifiable data SHALL NOT be written to application logs. |
| `DR-10` | Schema changes SHALL be forward versioned migrations; destructive migrations require an approved rollback plan. |

### 3.4.3 Retention

| Data | Retention |
| --- | --- |
| Ledger entries / transactions | Indefinite — never deleted |
| Audit logs | Indefinite for project lifetime |
| Refresh tokens | Deleted on expiry or revocation |
| Idempotency keys | ≥ 24 hours |
| Notifications | 90 days |
| Simulation events | 30 days |

---

## 3.5 Use Cases

### UC-01 — Register and verify phone

| Field | Value |
| --- | --- |
| **Actor** | Guest |
| **Precondition** | Email and phone not already registered |
| **Trigger** | User submits registration form |
| **Main flow** | 1. Enter name, email, phone, password. 2. System validates uniqueness and password strength. 3. System stores account (`unverified`) and sends OTP. 4. User enters OTP. 5. System verifies, marks `verified`, creates wallet + ledger accounts. 6. System issues tokens and logs the user in. |
| **Alternate flow** | 4a. OTP wrong → increment attempt counter; after 5 attempts, lock and require resend. 4b. OTP expired → require resend. |
| **Exception flow** | Email/phone already registered → `ALREADY_EXISTS`, offer login. |
| **Postcondition** | Verified user with an `active` wallet. |

### UC-02 — Add money (deposit)

| Field | Value |
| --- | --- |
| **Actor** | Authenticated user |
| **Precondition** | Wallet `active` |
| **Trigger** | User initiates a deposit |
| **Main flow** | 1. Select simulated source + amount. 2. System creates deposit `pending` and calls Mock Bank. 3. Provider approves. 4. System posts balanced ledger entries crediting the wallet. 5. Deposit → `success`; balance increases; notification issued. |
| **Alternate flow** | 3a. Provider delays → deposit stays `pending`; client polls; webhook later confirms exactly once. |
| **Exception flow** | 3b. Provider rejects → deposit `failed`; **no** ledger write; balance unchanged; clear error shown. |
| **Postcondition** | Balance increased iff approved. |

### UC-03 — Send money (P2P transfer)

| Field | Value |
| --- | --- |
| **Actor** | Authenticated user (sender) |
| **Precondition** | Sender wallet `active`; sufficient balance; PIN set |
| **Trigger** | Sender confirms a transfer |
| **Main flow** | 1. Enter recipient phone/wallet ref. 2. System returns preview (name, masked ref). 3. Enter amount. 4. System shows confirmation summary. 5. Sender enters transaction PIN. 6. System validates PIN, idempotency key, balance, status, limits. 7. Inside one DB transaction: lock both accounts, post debit + credit legs, insert transfer `success`, record idempotency response. 8. Return reference + receipt. 9. Recipient notified. |
| **Alternate flow** | 6a. Insufficient funds → `INSUFFICIENT_FUNDS`, abort before any write. 6b. Duplicate key → return original stored response, no second posting. |
| **Exception flow** | 6c. Recipient suspended → `RECIPIENT_UNAVAILABLE`. 6d. DB failure → full rollback; client may safely retry with same key. 6e. Wrong PIN → `INVALID_PIN`, attempt counter, lock after 5. |
| **Postcondition** | Both balances updated atomically; ledger balanced; exactly one transaction row. |

### UC-04 — Withdraw money

| Field | Value |
| --- | --- |
| **Actor** | Authenticated user |
| **Precondition** | Wallet `active`; linked simulated bank account |
| **Trigger** | User confirms withdrawal |
| **Main flow** | 1. Select destination + amount. 2. Validate balance and limits. 3. Post debit leg, mark `pending`. 4. Mock Bank approves → credit the provider-side clearing account; withdrawal `success`. |
| **Exception flow** | Provider rejects/timeouts → reverse the debit via compensating entry; withdrawal `failed`; user notified; balance restored. |
| **Postcondition** | Wallet debited exactly once, iff provider approved. |

### UC-05 — View history and receipt

| Actor | Authenticated user |
| --- | --- |
| **Main flow** | 1. Open history. 2. System returns paginated list (direction, status, amount, reference, date). 3. Apply date filter or reference search. 4. Open a transaction → full detail. 5. Request receipt → formatted payload with simulated-environment disclosure. |

### UC-06 — Pay by QR

| Actor | Payer (authenticated) |
| --- | --- |
| **Main flow** | 1. Open scanner (permission rationale shown). 2. Scan payee QR. 3. System resolves opaque payload → payee preview. 4. Enter amount. 5. Confirm + PIN. 6. Execute as UC-03. |
| **Exception** | Malformed/expired/consumed payload → `INVALID_QR` with guidance; no funds moved. |

### UC-07 — Administer and inspect

| Actor | Administrator |
| --- | --- |
| **Precondition** | JWT with `admin` role |
| **Main flow** | 1. View metrics (users, wallets, deposits, withdrawals, transfers, successes/failures). 2. Browse recent activity. 3. Open a transaction → drill into ledger entries; verify balanced. 4. Suspend a user → audit log entry. 5. Optionally inject a simulation scenario. |
| **Exception** | Non-admin token → `FORBIDDEN`. Attempt to directly edit a balance → rejected by design; must use compensating transaction (`FR-ADM-08`). |

### UC-08 — Survive backend restart

| Actor | System / Evaluator |
| --- | --- |
| **Trigger** | Backend process restarted mid-operation |
| **Main flow** | 1. Restart backend. 2. On recovery, all committed transactions remain. 3. In-flight uncommitted transactions rolled back. 4. Balances reconcile. 5. Pending provider callbacks resume without duplication. |
| **Postcondition** | Zero financial record loss; zero duplicate postings. |

---

# 4. Verification & Acceptance Strategy

### 4.1 Test levels

| Level | Scope | Tools |
| --- | --- | --- |
| **Unit (backend)** | Auth, balance calc, transfer validation, ledger math, status transitions, provider simulation | `go test` |
| **Unit (Flutter)** | Use cases, entities, providers, formatting, error mapping | `flutter test` (pure Dart, no Flutter binding for domain) |
| **Integration (backend)** | Backend ↔ PostgreSQL; wallet ↔ ledger; transfer ↔ simulation; auth ↔ authz; event → notification | `go test -tags=integration`, Dockerised Postgres |
| **Widget (Flutter)** | Registration, login, dashboard, transfer flow, history, loading/error states | `flutter test` |
| **E2E** | Full demo journey (PRD §6.5) | `integration_test` on emulator/device |
| **Concurrency** | Double-spend, parallel deposits, retried requests | Dedicated suite, ≥100 iterations |
| **Failure injection** | DB down, provider timeout/rejection/downtime, duplicate webhook, restart mid-flight | Scenario harness via `FR-SIM-04` |

### 4.2 Acceptance criteria (release gate)

| # | Criterion | Verified by |
| --- | --- | --- |
| AC-01 | Every ledger transaction has equal debits and credits | Reconciliation test + admin drill-down |
| AC-02 | Concurrent double-spend never overdraws | Concurrency suite (100 runs) |
| AC-03 | Retried transfer never double-posts | Idempotency test |
| AC-04 | Rejected deposit/withdrawal leaves no partial state | Failure-injection tests |
| AC-05 | Backend restart loses no records | UC-08 e2e |
| AC-06 | Balance always equals ledger-derived value | Reconciliation across all wallets |
| AC-07 | Domain layer imports nothing from Flutter/data | Static analysis / import lint |
| AC-08 | Non-admin cannot reach any `/admin/*` endpoint | Authorization tests |
| AC-09 | No secrets/PANs/passwords in logs | Log-scanning test |
| AC-10 | Simulated-environment disclosure visible on dashboard and receipts | Widget tests |
| AC-11 | Full demo journey passes end-to-end | Manual + automated e2e |
| AC-12 | All `M`-priority requirements implemented | Traceability matrix (Appendix B) |

---

# Appendix A — Error Codes

| Code | HTTP | Meaning | User guidance |
| --- | --- | --- | --- |
| `INVALID_CREDENTIALS` | 401 | Wrong email or password | "Check your email and password" |
| `TOKEN_EXPIRED` | 401 | Access token expired | Auto-refresh; re-login if refresh fails |
| `TOKEN_REUSED` | 401 | Revoked refresh token replayed | Force re-login (security event) |
| `FORBIDDEN` | 403 | Insufficient role / not owner | "You don't have access to this" |
| `ALREADY_EXISTS` | 409 | Duplicate email/phone | "Account already exists — log in" |
| `OTP_INVALID` | 400 | Wrong OTP | "Incorrect code" |
| `OTP_EXPIRED` | 400 | OTP past TTL | "Request a new code" |
| `OTP_LOCKED` | 429 | Too many attempts | "Too many attempts — resend" |
| `INVALID_PIN` | 400 | Wrong transaction PIN | "Incorrect PIN" |
| `PIN_LOCKED` | 429 | PIN attempts exhausted | "PIN locked — reset required" |
| `PIN_NOT_SET` | 409 | No transaction PIN | "Set a transaction PIN first" |
| `INSUFFICIENT_FUNDS` | 402 | Balance too low | "You have PKR X available" |
| `SELF_TRANSFER` | 400 | Sender == recipient | "Choose a different recipient" |
| `RECIPIENT_UNAVAILABLE` | 409 | Recipient wallet suspended/frozen | "Recipient can't receive right now" |
| `WALLET_SUSPENDED` | 409 | Outbound blocked | "Your wallet is suspended" |
| `LIMIT_EXCEEDED` | 402 | Daily/monthly limit hit | "Limit reached — try tomorrow" |
| `IDEMPOTENCY_CONFLICT` | 409 | Same key, different payload | "Retry with a new request" |
| `INVALID_AMOUNT` | 400 | Non-positive / malformed amount | "Enter a valid amount" |
| `AMOUNT_TOO_SMALL` | 400 | Below minimum | "Minimum is PKR 1.00" |
| `INVALID_QR` | 400 | Malformed/expired/consumed QR | "Scan a valid payment QR" |
| `CARD_FROZEN` | 409 | Card frozen | "Unfreeze the card first" |
| `CARD_LIMIT_EXCEEDED` | 402 | Card limit hit | "Card limit reached" |
| `PROVIDER_UNAVAILABLE` | 503 | Mock provider down | "Service temporarily unavailable" |
| `PROVIDER_TIMEOUT` | 504 | Provider no response | "Try again shortly" |
| `RATE_LIMITED` | 429 | Too many requests | "Slow down and retry" |
| `INTERNAL_ERROR` | 500 | Unexpected server fault | "Something went wrong" |

---

# Appendix B — Requirements Traceability

| Requirement group | PRD section | SRS section | Primary tests |
| --- | --- | --- | --- |
| Authentication | §5.1 | 3.2.1 | Unit (auth), widget (login/register), integration |
| Wallet | §5.2 | 3.2.2 | Unit (balance), integration (wallet↔ledger) |
| Transfers | §5.3 | 3.2.3 | Unit, integration, **concurrency**, idempotency |
| Deposits | §5.4 | 3.2.4 | Integration, failure injection |
| Withdrawals | §5.5 | 3.2.5 | Integration, failure injection |
| History/Receipts | §5.6 | 3.2.6 | Unit (pagination/filter), widget |
| Cards | §5.7 | 3.2.7 | Unit, integration |
| QR | §5.8 | 3.2.8 | Widget (scan), unit (payload) |
| Notifications | §5.9 | 3.2.9 | Integration (event → notification) |
| Admin | §5.10 | 3.2.10 | Integration (authz), audit assertions |
| Simulation | §5.11 | 3.2.11 | Failure-injection harness |
| Disclosure | §1.1 | 3.2.12 | Widget tests |
| Financial integrity | §9.2 | 3.2.13 | Reconciliation, concurrency, restart |
| Non-functional | §7 | 3.3 | Perf, security, portability suites |

---

# Appendix C — Architecture Decision Records

| # | Decision | Rationale |
| --- | --- | --- |
| **ADR-01** | **Provider + GetIt** for state and DI, not Riverpod. | The research doc suggested Riverpod; the mandated clean-architecture reference uses `ChangeNotifier` + `GetIt`. The blog is authoritative for architecture (PRD/§3.1.4). Layers remain identical either way; this is a presentation-layer choice only. |
| **ADR-02** | Balance derived from the ledger, never a mutable column. | Prevents drift; makes reconciliation authoritative (FR-WAL-03, FR-FIN-01). |
| **ADR-03** | Integer paisa for all money. | Eliminates float rounding defects (DC-03, DR-01). |
| **ADR-04** | Idempotency keys on every money-moving endpoint. | Client retries are unavoidable; makes them safe (FR-TRF-05). |
| **ADR-05** | Ledger append-only with compensating reversals. | Preserves auditability; mistakes are visible, not erased (FR-FIN-02). |
| **ADR-06** | Single Go service with modular internals for v1. | University timeline; service extraction deferred until the API contract is stable (PRD Q1). |
| **ADR-07** | Feature-first folder structure over layer-first. | Scales better; keeps a feature's three layers co-located (DC-06). |
| **ADR-08** | In-process event port with NATS behind it. | Allows v1 to run without NATS while preserving the async seam (PRD Q4). |
