# Mobile Wallet — Agent Prompt (Production)

Use this file to pick up assigned work for the MintVolt mobile wallet. This is a real app: production-ready quality, security, tests, and accessibility are required.

## 1) Fetch Your Task
1. Check your assigned GitHub Issues (filter by your GitHub handle or label `assignee:<GITHUB_HANDLE>`) and cross-check `docs/task-assignments.md`.
   - `akbarhayat` (Akbar): Workstreams A, C, D
   - `Noman-Ahmad855` (Noman): Workstream B
   - `AimalShah` (AimalShah): Workstreams E, F
2. Pick the highest-priority `TODO` issue in the current milestone (M1→M5).
3. Create a feature branch from `main` before making changes (e.g., `feat/mw-001-design-tokens`).
4. Read the linked requirements in `docs/PRD.md` and `docs/SRS.md` for the task IDs.
5. Read `docs/design-system.md` and `design-refference/storyboard.html` before UI work.

## 2) Required Context (read first)
- Product: `docs/PRD.md`
- Requirements: `docs/SRS.md`
- Design system (source of truth): `docs/design-system.md`
- Visual reference: `design-refference/wallet_mintvolt_screens (2).html`
- Full storyboard (47 screens): `design-refference/storyboard.html`
- Existing app: `lib/`, `test/`, `pubspec.yaml`

## 3) Relevant Agent Skills for Development
Load and follow the skills relevant to your task before writing code:

- **Planning & Specs**: `spec-driven-development`, `planning-and-task-breakdown`, `incremental-implementation`
- **Architecture & APIs**: `api-and-interface-design`, `codebase-design`, `domain-modeling`
- **UI & Design System**: `design-system`, `better-ui`, `refactoring-ui`, `design-everyday-things`
- **Testing & Quality**: `tdd` / `test-driven-development`, `code-review-and-quality`, `debugging-and-error-recovery`
- **Security, Observability & Performance**: `security-and-hardening`, `observability-and-instrumentation`, `performance-optimization`, `ci-cd-and-automation`
- **Git & PR Workflow**: `git-workflow-and-versioning`, `pr`

## 4) Copy-Paste Prompt for AI Agent

```text
You are implementing task <TASK_ID> (GitHub Issue #<ISSUE_NUMBER>) for the mobile-wallet-app (Flutter + Go/PostgreSQL backend).

Assignee: <GITHUB_HANDLE> (confirm in GitHub Issues and docs/task-assignments.md).
Task: <TASK_TITLE>
Requirements: <FR/NFR IDs from task-assignments.md>

Read first:
- docs/task-assignments.md (your task row + DoD)
- docs/PRD.md and docs/SRS.md (requirements)
- docs/design-system.md (pixel/tokens/motion)
- design-refference/storyboard.html (screen flow and missing states)

Relevant skills to apply (use those that fit this task):
- Specs & Planning: spec-driven-development, planning-and-task-breakdown, incremental-implementation
- Architecture & APIs: api-and-interface-design, codebase-design, domain-modeling
- UI & Design: design-system, better-ui, refactoring-ui, design-everyday-things
- Testing & Review: test-driven-development, code-review-and-quality, debugging-and-error-recovery
- Security & Ops: security-and-hardening, observability-and-instrumentation, performance-optimization, ci-cd-and-automation
- Git & PRs: git-workflow-and-versioning, pr

Implementation rules:
- Work on a dedicated branch created from `main` (e.g., `feat/<task-id>-<short-slug>`). Never commit directly to `main`.
- Match MintVolt design system pixel-perfectly (colors, type, spacing, radii, shadows, motion). No ad-hoc styles.
- Production-ready only: validation, error handling, loading/empty/error/offline states, accessibility (44px targets, 200% text, labels), secure logging.
- Financial correctness: backend is source of truth; integer paisa; no float money; immutable double-entry ledger; atomic DB transactions; idempotency for money-moving endpoints; no negative balances.
- Security: Argon2id passwords/PIN hashing (separate domains), JWT access/refresh rotation, object-level authZ, rate limiting, no secrets/PII/PAN/tokens in logs.
- Simulated environment must be clearly disclosed on dashboard and receipts/results.

Deliver:
1. Code changes in small, clean, reviewable commits on your feature branch.
2. Tests (unit/widget/integration as relevant; include concurrency/idempotency for money flows).
3. Docs updates (task status/notes in docs/task-assignments.md, any API/schema changes).
4. Verification commands run and results.
5. A Pull Request (PR) opened against `main` after finishing the issue.

Before finishing (PR requirement):
- Run format/analyze/tests relevant to changed code and confirm all pass.
- Check acceptance criteria from PRD/SRS and the Production Checklist.
- Push your feature branch and create a Pull Request against `main` (e.g., `gh pr create --base main --title "<TASK_ID>: <short summary>" --body "..."`):
  - Include `Closes #<ISSUE_NUMBER>` in the PR body so the issue links/closes automatically on merge.
  - Summarize changes, list verification commands & results, and note any assumptions/risks or follow-up tasks.
```

## 5) Per-Assignee Section

### akbarhayat (Akbar — GitHub: https://github.com/akbarhayat)
- Assigned: Workstream A (`MW-001..004`), Workstream C (`MW-020..025`), Workstream D (`MW-030..034`).
- Suggested start: `MW-001`, `MW-002`, `MW-003`, `MW-020`, `MW-021`.
- Workflow: branch from `main` → mark `IN PROGRESS` → implement & test → mark `DONE` → push branch & open PR (`Closes #<ISSUE_NUMBER>`).

### Noman-Ahmad855 (Noman — GitHub: https://github.com/Noman-Ahmad855)
- Assigned: Workstream B (`MW-010..015`).
- Suggested start: `MW-010`, `MW-011`, `MW-013`.
- Workflow: branch from `main` → mark `IN PROGRESS` → implement & test → mark `DONE` → push branch & open PR (`Closes #<ISSUE_NUMBER>`).

### AimalShah (GitHub: https://github.com/AimalShah)
- Assigned: Workstream E (`MW-040..043`), Workstream F (`MW-050..053`).
- Suggested start: `MW-040`, `MW-043`, `MW-050`.
- Workflow: branch from `main` → mark `IN PROGRESS` → implement & test → mark `DONE` → push branch & open PR (`Closes #<ISSUE_NUMBER>`).

## 6) Production Checklist (must pass)
- [ ] Pixel match to design system/reference.
- [ ] PRD/SRS acceptance criteria met.
- [ ] No secrets committed; env vars documented.
- [ ] Errors are typed and user-safe.
- [ ] Money operations atomic + idempotent + tested for concurrency.
- [ ] Ledger balanced and immutable.
- [ ] Simulated-environment disclosure present.
- [ ] Tests and static analysis pass.
- [ ] Feature branch pushed and PR opened against `main` linking the issue (`Closes #<ISSUE_NUMBER>`).
