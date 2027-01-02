# AI-Birthday — Product, UX and Engineering Audit

**Date:** 2027-01-02  
**Repository:** [yhsomani/AI-Birthday](https://github.com/yhsomani/AI-Birthday)  
**Audited baseline:** `main` @ `084585ac73269d936f64b26a966f107eecd692ab`  
**Working branch:** `audit/navigation-and-feature-inventory-2027-01`

## 1. Executive summary

The app has a coherent four-destination navigation shell and feature-oriented Flutter architecture. The four primary destinations are Today, People, Calendar and Activity. Settings is a secondary route. Person Form and Message Studio are reusable task screens reached through multiple valid entry routes; they are not duplicate implementations.

The current codebase has one active `PeopleRepository` adapter: `peopleRepositoryProvider` creates `DriftPeopleRepository`, and `PersonService` consumes the `PeopleRepository` interface. The historic `DriftPeopleStore` duplication finding is stale.

The current Drift schema is version 10, not version 7. The November implementation and graph documents were not synchronized with the later December code and must not be treated as current evidence without checking source and CI.

The latest verified CI baseline passed 747 Flutter tests, 101 Functions tests, 27 Firestore emulator tests, the Hosting build/check, both Android release APK flavors, the Play permission guard, and the production dependency audit. This does not establish real-device journeys or production Firebase/Hosting deployment.

**Readiness: PARTIAL.** The codebase has a green CI baseline and a well-defined product boundary, but device verification, production deployment evidence, privacy/data lifecycle decisions and several maintainability/accessibility items remain open.

## 2. Screen and interaction inventory

The current route and screen inventory is maintained in [ARCHITECTURE.md §4.3](ARCHITECTURE.md#43-router-shell-and-onboardinggate). It records:

- Onboarding, Dashboard/Today, People, Calendar, Activity/History and Settings.
- Shared Person Form create/edit and Message Studio person/birthday routes.
- Contextual subflows for CSV import, Calendar day details, Google sign-in, Gemini setup and quiet-hours editing.
- The intentional lack of a separate Settings tab.
- The local JSON export page as source-present but unreachable and approval-gated, not a shipped user flow.

The four shell destinations are the only primary navigation items. Settings is opened through shared settings actions. Add/Edit and Message Studio are task routes. Modals and sheets remain owned by their parent feature; they should not be promoted into parallel screens.

## 3. Verified strengths

| Area | Current evidence |
|---|---|
| Navigation | `StatefulShellRoute.indexedStack` with four destinations; unknown-route and collision tests exist |
| People | Shared create/edit form, repository-backed CRUD, CSV/device-contact import review, deletion Undo |
| Calendar | Month navigation, today shortcut, day detail and birthday resolution; regression coverage for pre-birth-year ages added on this branch |
| Dashboard | Action-needed, today, upcoming, and See all route; misleading automatic-preparation copy corrected on this branch |
| Message Studio | One screen for person/birthday entry, autosave, durable AI jobs, manual path, handoff and explicit sent confirmation |
| AI | Entitlement-first provider routing, user Gemini key/on-device Nano paths, prompt data escaping |
| Settings | Reminder preferences, Gemini configuration, billing and cloud controls with contextual flows |
| Data | Local-first Drift database, schema v10, calendar-date occurrence representation, draft revision and tombstone columns |

## 4. Findings and decisions

### Fixes or stale findings confirmed against current source

- The duplicate people persistence stack warning is stale; the current composition root uses one people repository adapter.
- The old schema v7 statement is stale; current source declares schema v10 and tests the v9-to-v10 tombstone migration.
- Message Studio load failures are caught and surfaced with retry; failed autosaves expose Save now and Discard edits.
- `AppFailure.userMessage` omits absent message/detail/action parts instead of generating trailing punctuation.
- AI prompt delimiters are escaped in user-provided names, facts, draft text and style requests.
- The Gemini key field disables suggestions, autocorrect and personalized IME learning.
- Calendar age labels are guarded against years before birth; Dashboard has a See all route.
- People Undo failure is logged and surfaced to the user. Person-form SMS reconciliation failure is logged rather than silently swallowed.

### Current changes on the audit branch

1. Replaced the Dashboard copy that implied automatic message preparation while that capability is disabled.
2. Added a Calendar regression test asserting that no non-positive age is shown before the recorded birth year.
3. Updated Architecture, Product, README and implementation evidence to the current navigation, repository ownership and schema v10.

These branch changes require their own CI run before they are treated as verified.

### Remaining work

| Priority | Finding | Direction |
|---|---|---|
| P1 | Android reminder/time-zone/time-set/exact-alarm recovery is not verified on devices; native receivers remain incomplete | Add device coverage and implement only the platform events required by the approved reminder contract |
| P2 | Notification payloads include a person's name unless the user enables Hide names | Keep the preference explicit; decide whether privacy-first default behavior is required before changing defaults |
| P2 | Soft-delete/PII retention and whole-device/account deletion lifecycle are not fully resolved | Record retention/purge policy and product decision before changing destructive behavior |
| P2 | Cloud backup is plaintext owner-scoped data and is not end-to-end encrypted | Keep disclosure explicit; security/privacy decision required before encryption or format migration |
| P3 | Settings, Message Studio and People screens contain large stateful widgets | Refactor into feature-owned sections/controllers with behavior-preserving tests |
| P3 | Localization and accessibility coverage are incomplete beyond the shared navigation and selected semantic controls | Establish coverage requirements, add missing labels/live regions and prepare a locale strategy |
| P3 | Design-token compatibility layers still coexist with canonical tokens | Migrate incrementally with contrast and golden coverage |

## 5. Approval-gated scope

Do not expose or implement these as if approved:

- Full-data JSON export: source and tests exist, but `DataExportPage` is not routed or linked from Settings; the Product document still treats full export as an open decision.
- In-app local wipe, cloud-backup deletion and account-deletion UX: backend pieces and product proposals do not equal an approved user flow.
- Automatic pre-drafting and automatic SMS: gated target capabilities, disabled by default; no permission to bypass the established manual-review and flavor boundaries.
- Sender-coordination backend: source exists but the mobile app does not call it; it is not evidence of autonomous WhatsApp delivery.

## 6. Verification boundary

Latest baseline: [GitHub Actions run 52711567878](https://github.com/yhsomani/AI-Birthday/actions/runs/52711567878), completed 2026-12-30.

**Passed in CI:** 747 Flutter tests; 101 Functions tests; 27 Firestore emulator tests; Hosting typecheck/tests/build; Play and personal release APK builds; Play APK permission guard; production dependency audit.

**Not established by that run:** Android device journeys, signed AAB, live Play Billing, production App Check, production Firebase/Firestore deployment, deployed Functions, Hosting production configuration, or external messaging-app behavior.

## 7. Implementation sequence

1. Run CI on the audit branch; keep the copy and calendar changes only if all relevant checks pass.
2. Reconcile the machine issue register against current source and tests; close only findings with concrete evidence.
3. Complete Android reminder/device verification and privacy/data-retention decisions.
4. Improve screen decomposition, localization and accessibility without changing the approved product scope.
5. Revisit export, deletion and automation only after the Product document records explicit approval.

**Verdict:** PARTIAL — the app's navigation and core flows are coherent, but a green CI baseline is not equivalent to production readiness.
