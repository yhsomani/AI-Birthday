# AI-Birthday — Agent Guidance

This file is the repository-level operating contract for AI coding agents and human contributors using AI assistance.

EGM artifact directory: .dev/egm

## 1. Project context

AI-Birthday is a local-first Android birthday and relationship assistant. It stores people and birthday data on-device, provides reminders, supports manual message drafting, optionally prepares AI-assisted drafts, and hands messages to user-selected apps for the user to review and send.

Read the canonical product, architecture, security, implementation, and operations documents before making a material change. The root `README.md` is the navigation entry point.

## 2. Evidence and source-of-truth rules

Use these authorities for different questions:

1. **Task authorization:** the user's current request and any explicit approval in the current task determine what work is authorized.
2. **Intended product behaviour:** `docs/PRODUCT.md`. Distinguish `[APPROVED]`, `[PROPOSED]`, `[OPEN]`, `[PARTIAL]`, and `[NOT IMPLEMENTED]`; a proposal or open decision is not approval.
3. **Technical contracts:** `docs/ARCHITECTURE.md`, `docs/SECURITY.md`, and `docs/OPERATIONS.md`.
4. **What is actually implemented:** current source, tests, build output, CI runs, and runtime/device evidence. Verify the relevant evidence; code presence alone does not prove production readiness.
5. **Status summary and traceability:** `docs/IMPLEMENTATION.md` and `docs/graph/`. Treat them as maintained summaries and verify important claims against current evidence.
6. **Generated maps and audit reports:** useful navigation and historical evidence, but not substitutes for the canonical documents or current source/test evidence.

When sources disagree, do not silently pick one, rewrite history, or report a guess as fact. Record the exact contradiction, gather current evidence, propose a resolution, and update the owning canonical document only after the decision is authorized. Historical conversations, agent memory, stale reports, and generated diagrams do not grant product approval.

## 3. Product invariants

Preserve the current approved product boundaries:

- **Local-first:** core people, birthday, calendar, reminder, history, and manual drafting workflows must not require account creation or cloud connectivity. Respect Android permissions and report unavailable OS capabilities honestly.
- **Manual path remains complete:** an unavailable, locked, or failing AI provider must not block manual writing, saving, or supported handoff.
- **Entitlement-first AI:** BYOK credentials and on-device model availability do not bypass the app's entitlement gate.
- **Grounded drafts:** AI prompts use only recipient facts supplied by the user. Generated text remains editable; AI does not send messages or confirm delivery.
- **Handoff is not sending:** launching WhatsApp, SMS, a social app, or the Android share sheet is a handoff, not proof of sending or delivery. Only the explicit user confirmation flow may record that the user says they sent it.
- **Opt-in cloud:** cloud backup is off until the user opts in, is owner-scoped, and must not be described as end-to-end encrypted.
- **No surprise automation:** do not add autonomous or bulk personal-account messaging. Automatic pre-drafting and scheduled SMS are gated target capabilities, not permission to implement or advertise them without the required product decisions, consent, platform gates, and verification.

For detailed wording and status, consult `docs/PRODUCT.md` and `docs/SECURITY.md`. Do not weaken an invariant as an incidental implementation detail.

## 4. Platform and repository boundaries

- The supported application target documented by the repository is Android (Flutter), with `play` and `personal` flavors. Do not claim iOS support or add an iOS target without an explicit product decision.
- Keep Play Store and personal-flavor permission boundaries intact. In particular, do not introduce SMS/call-log permissions into the Play flavor.
- Treat `lib/` as the Flutter application, `android/` as the native Android layer, `backend/functions/` as Firebase Functions, `backend/hosting/` as the public site, and `docs/graph/` as the generated documentation/traceability system. Confirm current paths before editing; do not assume historical monorepo layouts are active.
- Never commit credentials, signing keys, API secrets, personal records, real contact exports, or unredacted logs.
- Do not expose raw exceptions, personal information, API keys, or message contents through logs or user-facing errors. Follow the security and logging conventions already present.

## 5. EGM workflow policy

Use the official [Elephant-Goldfish Model (EGM)](https://github.com/google/elephant-goldfish-model) plugin; do not copy or fork its runtime skills into this repository.

- Use the full design-first workflow for new features, cross-module changes, product/architecture decisions, data migrations, authentication, billing, AI-provider changes, privacy/security changes, external integrations, and automation.
- Use EGM's lightweight workflow for small, bounded bug fixes, refactors, and low-risk changes. Do not impose a full design ceremony when it adds no value.
- The primary Elephant agent owns context, planning, synthesis, and the proposed resolution. Independent Goldfish reviewers challenge the artifact. The user remains the final authority for product, business, privacy, and other consequential decisions.
- Goldfish reviewers must receive the target artifact and an explicit, minimal evidence pack. Do not pass the Elephant's conversation transcript, private reasoning, or unstated answers that the artifact is meant to communicate.
- A fresh conversation is not automatically an isolated environment: host instructions, repository instruction files, filesystem state, and configured memory may still be visible. Test the selected host's isolation behaviour. If fresh-context isolation cannot be established, report the limitation and do not label same-context critique as a Goldfish review.
- Reviewers report findings; they do not directly rewrite the approved specification. The Elephant evaluates every finding, records accepted/rejected/deferred dispositions with reasons, and revises the artifact. A majority vote is not a decision rule.
- Do not implement from a draft, an unresolved review, or an unapproved design. A human approval must be explicit and discoverable in the task or review record.
- Scope changes discovered during implementation return to the design/approval step before they are built.

The project-specific workflow, command guidance, reviewer lenses, and readiness gates are in [`docs/EGM_WORKFLOW.md`](docs/EGM_WORKFLOW.md).

## 6. Implementation and verification

Before editing, inspect the relevant code, tests, configuration, and canonical documents. Prefer small, traceable changes and reuse the existing architecture.

Run the checks relevant to the changed surface. Common repository checks include:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --exclude-tags golden
(cd backend/functions && npm ci && npm run check)
(cd backend/hosting && npm ci && npm run check)
python3 docs/graph/tools/validate_docs.py
```

Do not claim a check passed unless it was actually run and its result was observed. Separate passed, failed, blocked, and not-run checks. Device behaviour, production deployment, store policy compliance, and external provider behaviour require corresponding evidence; a successful static test is not proof of those outcomes.

When changing graph inputs, regenerate the generated graph/mind map using the commands documented in the generated mind map and run the documentation validator. Do not hand-edit generated graph outputs.

## 7. Documentation discipline

- Keep each fact in its owning canonical document; link rather than duplicating whole specifications.
- Approved feature designs belong in `docs/designs/`. Temporary briefs, drafts, review reports, and scratch notes belong in the ignored `.dev/egm/` workspace.
- Update `docs/IMPLEMENTATION.md` only with verified implementation evidence and update the feature registry/graph when its source-of-truth inputs change.
- Never delete historical or duplicated documentation solely because it looks redundant. Trace references, generators, and migration records first; record disposition before removal.
- Use stable existing IDs from the feature registry and canonical documents. Do not invent or recycle IDs.
- Do not add fake metrics, unverified claims, placeholder integrations, or dummy production data.

## 8. Completion report

For any material task, report:
- the outcome and scope completed;
- files changed and why;
- decisions made versus decisions still requiring the user;
- tests/checks actually run, with results;
- checks not run and why;
- known risks, evidence gaps, and follow-up work.

A concise report is preferred, but a truthful and complete one is mandatory.
