# Product Requirements Document (PRD)

## Digital Wallet & Payment System — `mobile-wallet-app`

| Field | Value |
| --- | --- |
| **Document version** | 1.0 |
| **Status** | Approved for development |
| **Date** | 2026-12-08 |
| **Primary source** | [`Mobile Wallet Research.md`](./Mobile%20Wallet%20Research.md) |
| **Domain** | FinTech / Digital Payments |
| **Product type** | Semester project (simulated financial environment) |
| **Client platform** | Flutter (Android + iOS) |
| **Server** | Go + PostgreSQL |
| **Currency** | PKR (simulated money) |
| **Inspiration** | NayaPay, SadaPay |

---

## 1. Background

Digital payment apps have become a core part of everyday financial activity in Pakistan.
Products like **NayaPay** and **SadaPay** let users hold money, transfer funds, pay merchants,
and review their financial history entirely from a smartphone.

This project builds a functionally equivalent digital wallet so that the engineering behind
such a system — not merely the appearance of one — can be demonstrated end to end.

**The core problem this product solves:** a payment app can *look* correct while being
financially wrong. Balances drift, duplicate payments slip through, and failures leave
money in an inconsistent state. This product exists to prove that a wallet can move money
between two screens **and** keep a correct, immutable, reconcilable record of every rupee.

### 1.1 The product's defining constraint

The system operates on **simulated PKR** against **simulated banking providers**. It never
connects to a real bank, Raast, Visa, or Mastercard, and never processes a real transaction.

This constraint is deliberate: it removes regulatory and financial risk while preserving the
full engineering problem — concurrency, idempotency, double-entry accounting, and failure
recovery.

> The app must **prominently and persistently disclose** that it is a simulated financial
> environment. This is a product requirement, not a disclaimer footnote. (See `FR-DSCL-01`.)

---

## 2. Goals & Non-Goals

### 2.1 Goals

| ID | Goal |
| --- | --- |
| **G1** | Ship a working Flutter wallet app backed by a real Go API and PostgreSQL database. |
| **G2** | Implement correct **double-entry accounting** with immutable ledger records. |
| **G3** | Guarantee **financial consistency** under concurrency — balances never go negative, transfers never duplicate. |
| **G4** | Deliver the full core user journey: register → deposit → transfer → receipt → history. |
| **G5** | Simulate external banking providers realistically, including rejection, delay, and downtime. |
| **G6** | Provide an administrative dashboard that observes but cannot silently mutate financial records. |
| **G7** | Produce an automated test suite that proves financial correctness, not just code coverage. |

### 2.2 Non-Goals

| ID | Non-goal | Rationale |
| --- | --- | --- |
| **NG1** | Real money movement or settlement | University scope; no licensing. |
| **NG2** | Real card issuance (Visa/Mastercard) | Cards are simulated test data only. |
| **NG3** | Connection to Pakistan's Raast infrastructure | Mock adapter only, API-compatible in shape. |
| **NG4** | KYC / AML / regulatory compliance | No real users, no real funds. |
| **NG5** | Merchant acquiring / payment gateway | Out of scope for v1. |
| **NG6** | Production App Store / Play Store release | Demonstration build only. |
| **NG7** | Multi-currency support | PKR only. |
| **NG8** | Web / desktop clients | Android and iOS only. |

---

## 3. Target Users

### 3.1 Personas

**P1 — Ali, the sender**
A university student who tops up his wallet from a simulated bank account and sends money
to friends. Cares that the transfer is instant, that the receipt is correct, and that he
never accidentally sends money twice.

**P2 — Ahmed, the receiver**
A friend who receives money. Cares that the balance updates immediately and that the
notification is accurate.

**P3 — Sana, the card user**
Wants a virtual debit card to simulate online payments, with a spending limit she controls
and the ability to freeze the card instantly.

**P4 — The administrator**
A project demonstrator who monitors users, wallets, transactions, and ledger entries, and
must prove to an audience that the financial records are internally consistent.

**P5 — The evaluator (university)**
Reviews the system for architectural soundness, test quality, and financial correctness.

### 3.2 User classes

| Class | Access | Auth level |
| --- | --- | --- |
| Guest | Registration, login, password recovery | None |
| Authenticated user | All wallet, transfer, card, QR, notification features | JWT access + refresh + transaction PIN |
| Administrator | Dashboard, user management, transaction inspection, audit logs | JWT with `admin` role |

---

## 4. Value Proposition

For a wallet user: **"Money moves correctly, and I can prove it."**

Concretely, the product promises:

1. **Instant, verifiable transfers** — every transfer produces a reference and a receipt.
2. **No lost money** — failures roll back completely; no partial state.
3. **No duplicate money** — idempotency keys make retried requests safe.
4. **A complete audit trail** — every balance change is backed by balanced ledger entries.
5. **Safe failure** — the app behaves correctly when the bank simulator times out, rejects,
   or goes down.

---

## 5. Feature Requirements

Priority uses **MoSCoW**: **M**ust have (v1), **S**hould have (v1 if time permits),
**C**ould have (stretch), **W**on't have this time.

### 5.1 Authentication & Identity — `M`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-AUTH-01` | Register with name, email, and phone number. | M |
| `FR-AUTH-02` | Log in with credentials; receive JWT access + refresh tokens. | M |
| `FR-AUTH-03` | Verify phone number via OTP before wallet activation. | M |
| `FR-AUTH-04` | Secure logout that invalidates the session. | M |
| `FR-AUTH-05` | Change password (requires current password). | M |
| `FR-AUTH-06` | Recover account via password reset flow. | S |
| `FR-AUTH-07` | Manage profile (display name, avatar, contact details). | S |
| `FR-AUTH-08` | Set and confirm a 6-digit **transaction PIN** used to authorize money movement. | M |
| `FR-AUTH-09` | Refresh token rotation with reuse detection. | M |
| `FR-AUTH-10` | Biometric unlock of the stored session (`local_auth`). | C |

**Acceptance criteria**
- Passwords hashed with **Argon2id**; never stored or logged in plaintext.
- A wallet is created automatically on successful registration + OTP verification.
- Refresh token reuse invalidates the whole token family.

---

### 5.2 Digital Wallet — `M`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-WAL-01` | Every registered user receives exactly one wallet, created automatically. | M |
| `FR-WAL-02` | Wallet exposes a unique wallet ID and a human-readable account reference. | M |
| `FR-WAL-03` | Display available balance in PKR, derived from the ledger (not a mutable column). | M |
| `FR-WAL-04` | Expose wallet status (`active`, `suspended`, `frozen`). | M |
| `FR-WAL-05` | Enforce daily and monthly transaction limits. | S |
| `FR-WAL-06` | Show account information (holder name, wallet ID, status). | M |
| `FR-WAL-07` | Suspend/freeze a wallet, blocking outbound movement. | S |

**Acceptance criteria**
- Balance = `SUM(credits) - SUM(debits)` over the wallet's ledger account; a direct
  `UPDATE wallets.balance` is forbidden.
- A suspended wallet rejects outbound transfers with a typed error, not a generic failure.

---

### 5.3 Money Transfers (P2P) — `M`

The canonical flow. Nine ordered steps:

1. Enter recipient phone number or wallet ID.
2. Retrieve and display recipient information (name + masked wallet ID).
3. Enter transfer amount.
4. Confirm the transaction summary.
5. Authenticate with **transaction PIN**.
6. Backend processes the transfer inside a DB transaction.
7. Both wallet balances update atomically.
8. Generate a unique transaction reference.
9. Display a success or failure receipt.

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-TRF-01` | Send money to another registered user by phone number or wallet ID. | M |
| `FR-TRF-02` | Preview recipient identity before the user commits. | M |
| `FR-TRF-03` | Require transaction PIN confirmation for every transfer. | M |
| `FR-TRF-04` | Process atomically — both legs succeed or both fail. | M |
| `FR-TRF-05` | Reject duplicate submissions via idempotency key. | M |
| `FR-TRF-06` | Reject transfers exceeding available balance. | M |
| `FR-TRF-07` | Reject transfers to self. | M |
| `FR-TRF-08` | Generate an immutable, unique transaction reference. | M |
| `FR-TRF-09` | Produce a shareable/downloadable receipt. | S |
| `FR-TRF-10` | Support scheduled/recurring transfers. | W |

**Acceptance criteria (concurrency)**
> A user with PKR 5,000 submits two simultaneous PKR 4,000 transfers.
> **Exactly one succeeds. The wallet balance never goes negative.**

---

### 5.4 Add Money (Deposits) — `M`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-DEP-01` | Initiate a deposit from a simulated bank account or test top-up. | M |
| `FR-DEP-02` | Mock bank provider approves or rejects the deposit. | M |
| `FR-DEP-03` | A rejected deposit credits nothing and leaves no partial state. | M |
| `FR-DEP-04` | Support delayed / asynchronous deposit confirmation. | S |
| `FR-DEP-05` | Handle duplicate provider webhooks idempotently. | M |

---

### 5.5 Withdraw Money — `M`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-WDR-01` | Withdraw to a linked simulated bank account. | M |
| `FR-WDR-02` | Validate available balance before debiting. | M |
| `FR-WDR-03` | Mock provider may reject or time out; wallet must not lose funds on failure. | M |
| `FR-WDR-04` | Withdrawal limits per day/month. | S |

---

### 5.6 Transaction History & Receipts — `M`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-TXN-01` | List all transactions for the user's wallet. | M |
| `FR-TXN-02` | Show full detail for a single transaction. | M |
| `FR-TXN-03` | Filter by date range. | M |
| `FR-TXN-04` | Search by transaction reference. | M |
| `FR-TXN-05` | Clearly distinguish incoming vs outgoing. | M |
| `FR-TXN-06` | Show status: `pending`, `success`, `failed`. | M |
| `FR-TXN-07` | Generate a downloadable receipt (PDF/shareable image). | S |
| `FR-TXN-08` | Paginate efficiently for large histories. | M |

---

### 5.7 Virtual Debit Cards — `S`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-CRD-01` | Generate a virtual debit card. | S |
| `FR-CRD-02` | Display masked card number (show only last 4). | M |
| `FR-CRD-03` | Freeze and unfreeze a card. | S |
| `FR-CRD-04` | Set per-card spending limits. | S |
| `FR-CRD-05` | Simulate an online card payment against the wallet. | S |
| `FR-CRD-06` | Per-card transaction history. | S |
| `FR-CRD-07` | Issue real Visa/Mastercard credentials. | W |

---

### 5.8 QR Payments — `S`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-QR-01` | Generate a personal payment QR code. | S |
| `FR-QR-02` | Scan another user's QR with the camera (`mobile_scanner`). | S |
| `FR-QR-03` | Resolve the scanned code to recipient details. | S |
| `FR-QR-04` | Enter amount → confirm → complete payment. | S |
| `FR-QR-05` | QR payload contains only an opaque wallet/payment reference — **never** account numbers, tokens, or PII. | M |

---

### 5.9 Notifications — `S`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-NTF-01` | In-app notification list. | S |
| `FR-NTF-02` | Notify on: transfer sent, transfer received, failed transaction, deposit, withdrawal, card activity, account events. | S |
| `FR-NTF-03` | Publish transaction events to NATS JetStream for async consumers. | S |
| `FR-NTF-04` | Push notifications (FCM). | C |
| `FR-NTF-05` | Notification preferences per type. | C |

---

### 5.10 Administrative Dashboard — `S`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-ADM-01` | Total registered users; active vs suspended wallets. | S |
| `FR-ADM-02` | Aggregate totals: deposits, withdrawals, transfers, successes, failures. | S |
| `FR-ADM-03` | Recent financial activity feed. | S |
| `FR-ADM-04` | User account management (view, suspend, unsuspend). | S |
| `FR-ADM-05` | Transaction inspection drill-down into ledger entries. | S |
| `FR-ADM-06` | Audit log viewer. | S |
| `FR-ADM-07` | Simulation provider controls (force reject / delay / downtime). | C |
| `FR-ADM-08` | **Any admin adjustment must create an auditable financial transaction. Silent mutation of balances or ledger records is forbidden.** | M |

---

### 5.11 Simulation & Environment — `M`

| ID | Requirement | Priority |
| --- | --- | --- |
| `FR-SIM-01` | Mock Bank: account creation, balance, deposits, withdrawals, approval/rejection, status queries. | M |
| `FR-SIM-02` | Mock Raast: IBAN lookup, recipient verification, payment initiation/confirmation, failure responses. | S |
| `FR-SIM-03` | Mock Card Processor: authorization, approval/rejection, limits, freezing, records. | S |
| `FR-SIM-04` | Simulator must be able to inject: success, rejection, insufficient funds, delayed response, provider downtime, duplicate webhook, payment timeout. | M |
| `FR-SIM-05` | Persistent disclosure that the environment is simulated. | M |

---

## 6. Key User Journeys

### 6.1 Primary journey — "Send money"

```
Register → OTP verify → wallet auto-created → Simulated deposit (PKR 10,000)
  → Balance shows 10,000
  → Enter recipient (Ahmed's phone) → preview "Ahmed A."
  → Enter 3,000 → confirm → enter transaction PIN
  → Backend: DB transaction, 2 ledger legs, idempotency check
  → Success receipt with reference  → Ahmed sees balance 3,000 + notification
```

### 6.2 Failure journey — "Transfer exceeds balance"

```
Enter 20,000 with 10,000 available → confirm → PIN
  → Backend rejects BEFORE any ledger write
  → Balance unchanged (10,000)  → Typed error: INSUFFICIENT_FUNDS
  → Clear, actionable error message (not "something went wrong")
```

### 6.3 Concurrency journey — "Double spend"

```
Balance 5,000 → two simultaneous 4,000 transfer requests
  → Row lock / serializable isolation
  → Exactly one succeeds, one fails with INSUFFICIENT_FUNDS
  → Balance = 1,000, never negative  → Exactly one ledger transaction exists
```

### 6.4 Recovery journey — "Provider outage"

```
Deposit requested → mock bank times out → status stays PENDING
  → Retry is safe (idempotency key) → provider recovers → webhook arrives once
  → Balance credited exactly once  → User sees status transition PENDING → SUCCESS
```

### 6.5 Demonstration journey (final review)

1. Register Ali and Ahmed.
2. Log in as Ali; deposit PKR 10,000; verify balance.
3. Log in as Ahmed; verify initial balance.
4. Ali transfers PKR 3,000 to Ahmed.
5. Verify both balances.
6. Display the receipt.
7. Attempt an invalid transfer; show its rejection.
8. Open the admin dashboard; inspect the transaction and ledger records.
9. **Restart the backend.**
10. Verify all balances and records survived intact.

---

## 7. Success Metrics

### 7.1 Functional

| Metric | Target |
| --- | --- |
| Ledger transactions with `SUM(debits) == SUM(credits)` | 100% |
| Concurrent double-spend attempts resulting in overdraw | 0 |
| Duplicate payments from retried requests | 0 |
| Transfers with a complete, balanced ledger pair | 100% |
| Balance reconciliation mismatches | 0 |

### 7.2 Quality

| Metric | Target |
| --- | --- |
| Backend unit + integration tests passing | 100% |
| Flutter widget tests for critical flows | All of: auth, dashboard, transfer, history |
| Concurrency test suite | Passes consistently over 100 runs |
| Crash-free sessions (demo build) | ≥ 99% |

### 7.3 Performance (NFR targets — see SRS §3.3)

| Metric | Target |
| --- | --- |
| Transfer API p95 latency | < 500 ms (local) |
| Wallet balance read p95 | < 200 ms |
| App cold start to interactive | < 3 s |
| History page load (first 20) | < 400 ms |

---

## 8. Release Plan

Maps to the research document's development phases.

| Phase | Name | Scope | Exit criteria |
| --- | --- | --- | --- |
| **P1** | Research & Planning | Architecture study, DB design, API spec | This PRD + SRS approved |
| **P2** | Backend Foundation | Go project, PostgreSQL, migrations, auth, JWT | Register/login/refresh works end-to-end |
| **P3** | Financial Engine | Wallets, ledger accounts, double-entry, transfers, idempotency | Concurrency suite passes; balances reconcile |
| **P4** | Banking Simulation | Mock bank, deposits, withdrawals, injected failures | All `FR-SIM-04` scenarios reproducible |
| **P5** | Flutter Application | Clean Architecture scaffold, auth, dashboard, transfer, history | Core journey demoable on device |
| **P6** | Advanced Features | QR, virtual cards, notifications, receipts, admin dashboard | `S`-priority features complete |
| **P7** | Testing & Documentation | Full test suite, API docs, architecture docs, demo prep | All §7 metrics met |

**Build philosophy:** *the financial engine first, verified for correctness, then the mobile app.*
The Flutter client must never be the first place a financial bug is discovered.

---

## 9. Assumptions, Risks & Dependencies

### 9.1 Assumptions

- All monetary values are simulated; no real funds are at risk.
- PKR only; amounts stored as **integer minor units (paisa)**, never floats.
- The backend is the single source of truth — the client never computes balances.
- A single Go binary with modular internals is acceptable for v1; the research doc's
  multi-service layout can be split later without changing the API contract.

### 9.2 Risks

| Risk | Impact | Likelihood | Mitigation |
| --- | --- | --- | --- |
| Financial inconsistency under concurrency | Critical | Medium | DB transactions, row locking, idempotency keys, reconciliation job, dedicated concurrency tests |
| Duplicate payment from client retry | Critical | High | Idempotency keys on every money-moving endpoint |
| Ledger drift from manual balance edits | Critical | Medium | Balance derived from ledger only; admin actions create compensating transactions |
| Float rounding errors | High | Medium | Integer paisa everywhere; forbid `double` for money |
| Token theft / session misuse | High | Low | Argon2id, secure storage, refresh rotation + reuse detection, short-lived access tokens |
| Mock provider behaving unlike a real bank | Medium | Medium | Inject timeout, delay, duplicate webhook, downtime scenarios in simulation |
| Scope creep (cards, QR, admin all "must have") | Medium | High | MoSCoW prioritization; `S` features gated on P3 exit criteria |
| Client-side logic drift from backend rules | Medium | Medium | Client mirrors validation only for UX; server always authoritative |

### 9.3 Dependencies

- Go, Flutter/Dart SDK, PostgreSQL, Docker.
- University technology requirements (Go backend, Flutter frontend).
- Reference course: [Go Microservices Payments System – CodeWise](https://youtu.be/AVy0hy4qSnQ).

---

## 10. Open Questions

| # | Question | Owner | Status |
| --- | --- | --- | --- |
| Q1 | Single Go service vs. microservices for v1? | Architecture | **Open** — default to single service, modular internals |
| Q2 | Admin dashboard as Flutter feature vs. separate web app? | Product | **Open** — default to a Flutter feature behind an admin role |
| Q3 | Receipt format: PDF vs. shareable image? | Product | **Open** — default to PNG share sheet |
| Q4 | NATS/Redis required for v1, or in-process events first? | Architecture | **Open** — default to in-process, abstract behind an event port |
| Q5 | OTP delivery simulated in-app only, or via a mock SMS provider? | Product | **Open** — default to in-app display for demo |

---

## 11. Related Documents

- [`Mobile Wallet Research.md`](./Mobile%20Wallet%20Research.md) — original research and technical planning
- [`SRS.md`](./SRS.md) — Software Requirements Specification (testable requirements)
- `README.md` — architecture and project structure
