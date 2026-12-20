# Mobile Wallet — Production Task Assignments

| Field | Value |
|---|---|
| Version | 1.0 |
| Date | 2026-12-16 |
| Source of truth | `docs/PRD.md`, `docs/SRS.md`, `docs/design-system.md`, `design-refference/wallet_mintvolt_screens (2).html`, `design-refference/storyboard.html` |
| GitHub contributors (fetched) | `AimalShah` (https://github.com/AimalShah) — only contributor |

## Assignment Rule
- All tasks are assigned to **AimalShah** (real GitHub contributor). 
- Label format: `assignee:AimalShah` + workstream label.
- Status: `TODO` unless noted.
- Definition of Done applies to every task: code + tests + docs updated + no secrets + lint/analyze clean + acceptance criteria met.

## Global Production Definition of Done
- [ ] Implements PRD/SRS requirement IDs listed.
- [ ] Matches `docs/design-system.md` (tokens, spacing, typography, states, motion, accessibility).
- [ ] Handles loading/empty/error/offline/permission states where applicable.
- [ ] No client-side balance/ledger mutation; server is source of truth.
- [ ] Input validation (client + server), typed errors, safe logging (no secrets/PII/PAN/tokens).
- [ ] Unit/widget/integration tests added; financial flows have concurrency/idempotency tests.
- [ ] Analytics/audit events defined for critical actions; feature flags where risky.
- [ ] Accessibility: 44px targets, contrast, text scaling 200%, screen reader labels.
- [ ] Simulated-environment disclosure visible where required.

## Workstream A — Foundation & Design System (assignee:Akbar)
| ID | Task | PRD/SRS | Priority | Status |
|---|---|---|---|---|
| MW-001 | **Design tokens & theme**: implement MintVolt tokens (color/type/spacing/radius/shadow/motion) as Flutter theme/Token classes; include shimmer/count-up/skeleton primitives; respect reduced motion. | NFR-USAB, NFR-MAINT | P0 | TODO |
| MW-002 | **Component library**: build reusable components (AppTopBar, Primary/Secondary/Ghost Button, TextField, OTP/PIN input, AmountDisplay, HeroBalanceCard, TransactionTile, OptionCard, Chip/Tag, BottomNav, Sheet, Banner, Empty/Error/Offline states, Success/Failure badge). Pixel-match reference. | UI-01, FR-DSCL-01 | P0 | TODO |
| MW-003 | **App shell & navigation**: implement router, auth guard, bottom-nav shell (Home/Activity/Cards/Profile), deep-link/QR route handling, simulated-environment banner. | 3.1.1, FR-DSCL-01/02 | P0 | TODO |
| MW-004 | **Design QA checklist**: add visual regression/golden tests for key screens (splash, sign-in, dashboard, transfer review, result, activity, profile) against design-system specs. | NFR-MAINT | P1 | TODO |

## Workstream B — Auth & Identity (assignee:Noman)
| ID | Task | PRD/SRS | Priority | Status |
|---|---|---|---|---|
| MW-010 | **Registration + OTP verification**: signup (name/email/phone/password), OTP send/verify/resend timer, wallet auto-create on verified account; server-side validation. | FR-AUTH-01/03, DC-08 | P0 | DONE (PR pending) |
| MW-011 | **Login/session**: email/phone + password login, JWT access/refresh storage in secure storage, refresh rotation/reuse detection, logout invalidation. | FR-AUTH-02/04/09, NFR-SEC-02/03 | P0 | TODO |
| MW-012 | **Password recovery**: forgot password, OTP/email reset, reset password, session invalidation policy; rate limit. | FR-AUTH-05/06 | P1 | TODO |
| MW-013 | **Transaction PIN**: create/confirm PIN, verify PIN for money movement, change PIN, lockout/backoff on repeated failures; hashed with separate domain/salt. | FR-AUTH-08, NFR-SEC-01 | P0 | TODO |
| MW-014 | **Biometric unlock**: local_auth gate for session unlock; fallback to password/PIN; never bypasses server auth for money actions. | FR-AUTH-10, AUTH-007/009 | P1 | TODO |
| MW-015 | **Profile/KYC status**: view/edit profile, verification status screen (simulated), personal info validation. | FR-AUTH-07, KYC-001 | P1 | TODO |

## Workstream C — Wallet, Ledger & Money Movement (assignee:Akbar)
| ID | Task | PRD/SRS | Priority | Status |
|---|---|---|---|---|
| MW-020 | **Wallet core**: wallet model (single per user), balance derived from ledger, status active/suspended/frozen, account info API/UI. | FR-WAL-01..07 | P0 | TODO |
| MW-021 | **Double-entry ledger**: immutable append-only ledger, integer paisa, balanced debit/credit per transaction, reversal-only corrections, reconciliation routine. | FR-FIN-01..06, DC-03/04 | P0 | TODO |
| MW-022 | **P2P transfer**: recipient lookup, preview, amount/note, review, PIN confirm, atomic transfer, idempotency key, self-transfer/balance/limit checks, receipt/reference. | FR-TRF-01..11 | P0 | TODO |
| MW-023 | **Deposits (add money)**: method selection, amount, provider mock approve/reject/pending/timeout, idempotent webhook handling, receipt. | FR-DEP-01..06, FR-SIM-01/04 | P0 | TODO |
| MW-024 | **Withdrawals**: linked account/method, amount, balance/limit validation, provider outcomes, no-loss-on-failure, receipt. | FR-WDR-01..04 | P0 | TODO |
| MW-025 | **Limits & risk controls**: daily/monthly limits, velocity checks, frozen/suspended wallet blocking, admin-visible flags. | FR-WAL-05, NFR-SEC | P1 | TODO |

## Workstream D — Transactions, QR, Cards, Notifications (assignee:Akbar)
| ID | Task | PRD/SRS | Priority | Status |
|---|---|---|---|---|
| MW-030 | **Activity/history**: paginated list, filters (date/type/status/direction), search by reference, detail view, incoming/outgoing styling, receipt share/download. | FR-TXN-01..09 | P0 | TODO |
| MW-031 | **QR receive/pay**: generate personal QR (opaque payload), scan QR, resolve recipient, amount/confirm/pay, expiry/single-use for request QR. | FR-QR-01..06, NFR-SEC | P1 | TODO |
| MW-032 | **Virtual cards**: issue simulated card, masked PAN display only, freeze/unfreeze, spending limit, simulated card payment, per-card history. | FR-CRD-01..07 | P1 | TODO |
| MW-033 | **Notifications**: in-app notification center, event types (transfer/deposit/withdraw/card/account), read state, deep links; no secrets in payloads. | FR-NTF-01..06 | P1 | TODO |
| MW-034 | **AI assistant (simulated)**: chat UI per design, safe intents (balance/spend summary/recent activity/freeze card shortcut) backed by real read APIs; no invented money actions without confirmation. | CHAT-001, NFR-SEC | P2 | TODO |

## Workstream E — Admin, Simulation, Observability (assignee:AimalShah)
| ID | Task | PRD/SRS | Priority | Status |
|---|---|---|---|---|
| MW-040 | **Mock providers**: bank/raast/card simulators with success/reject/insufficient_funds/delay/downtime/duplicate_webhook/timeout scenarios; resettable state. | FR-SIM-01..05 | P0 | TODO |
| MW-041 | **Admin dashboard/API**: metrics, users/wallets, transaction drill-down to ledger entries, audit log, suspend/unsuspend; compensating adjustment tx only (no silent mutation). | FR-ADM-01..09 | P1 | TODO |
| MW-042 | **Observability & audit**: structured logs, request IDs, audit log for auth/money/admin actions, metrics/traces hooks, error reporting; redact sensitive fields. | NFR-SEC-08/12, NFR-REL | P1 | TODO |
| MW-043 | **Security hardening**: rate limiting, authZ object checks, idempotency middleware, input schemas, TLS config, secret management, dependency audit. | NFR-SEC-01..12 | P0 | TODO |

## Workstream F — QA, Release, Docs (assignee:AimalShah)
| ID | Task | PRD/SRS | Priority | Status |
|---|---|---|---|---|
| MW-050 | **Test suite (financial correctness)**: unit tests for money math/ledger; integration tests for transfer atomicity, idempotency, concurrency (5k vs 2x4k), provider failures, webhook duplicates. | NFR-REL, FR-FIN | P0 | TODO |
| MW-051 | **E2E & accessibility tests**: golden/widget tests, end-to-end happy/sad paths, 200% text scaling, screen reader labels, touch targets. | NFR-USAB, NFR-MAINT | P1 | TODO |
| MW-052 | **CI/CD & release**: analyze/test/build pipelines, env config, migration workflow, seeded demo data, release checklist, store/demo build instructions. | NFR-MAINT/PORT | P1 | TODO |
| MW-053 | **Demo/runbook docs**: update README with setup/run/test/demo script, simulation controls, test credentials, known limitations, disclosure. | Docs | P1 | TODO |

## Suggested Milestones
- **M1 Foundation**: MW-001..004, MW-040, MW-043
- **M2 Auth + Wallet**: MW-010..015, MW-020..021
- **M3 Money Movement**: MW-022..025, MW-050
- **M4 Full Product**: MW-030..034, MW-041..042
- **M5 Hardening/Release**: MW-051..053

## Progress Notes

### MW-010 — Registration + OTP verification (Noman)
- **Branch:** `feat/mw-010-registration-otp` (from `main`).
- **Client implementation:**
  - Signup form validates name, email, Pakistani phone and password mix before
    any network call; the backend remains authoritative (SRS `FR-AUTH-11`).
  - Registration issues the OTP; verification issues the token pair and
    persists it in platform secure storage.
  - Added six-cell OTP input with paste/autofill handling and a resend flow:
    5-minute expiry countdown, 45-second client cooldown, typed rate-limit
    errors and an explicit simulated-environment notice (no real SMS).
  - Added `POST /auth/otp/request` endpoint and `ResendOtp` use case through
    the clean architecture layers; registered in `AuthDi`.
  - Simulated-environment acknowledgement is required on signup.
- **Tests:** `test/features/auth/` — use-case validation (name/email/phone/password,
  code normalization, resend), provider state machine (OTP window, throttling,
  typed failures) and widget tests (disclosure, six OTP cells, cooldown).
- **Verification:** `flutter test` 29/29 pass; `flutter analyze` has no errors
  or warnings (16 pre-existing `deprecated_member_use` infos from the Flutter
  SDK's `material.dart` deprecation, unrelated to this change).
- **Server-side scope:** wallet auto-creation, Argon2id hashing, uniqueness,
  OTP TTL/attempt limits and rate limiting remain backend responsibilities
  (Workstream E / `MW-043`). The client never mutates balances or ledgers.
