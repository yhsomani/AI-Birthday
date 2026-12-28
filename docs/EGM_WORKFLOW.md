# EGM workflow for AI-Birthday

**Status:** Repository adoption guide  
**Method:** Official Elephant-Goldfish Model plugin  
**Repository format:** EGM Classic (single Markdown design documents), unless a future explicit project decision adopts OpenSpec.

## 1. Purpose

AI-Birthday uses EGM to make substantial changes understandable, independently reviewable, and implementation-ready before code is changed.

- **Elephant:** the primary agent that builds and maintains project context, facilitates decisions, drafts the specification, evaluates findings, and owns the proposed resolution.
- **Goldfish:** independent reviewers launched in fresh contexts. They test whether the artifact is self-contained and challenge omissions, ambiguity, contradictions, and risks.
- **Human owner:** approves product and architectural trade-offs and authorizes implementation.

EGM is a development workflow, not an application feature. Its runtime plugin is installed in the developer's selected AI environment; it is deliberately not vendored into this repository.

## 2. Installation and host support

Install the complete upstream plugin, not a copy of its `skills/` directory. EGM skills load shared reviewer personas, format modules, and document standards from the plugin package.

Use the current upstream installation guide before installation or upgrades:

- [Official EGM repository](https://github.com/google/elephant-goldfish-model)
- [Official harness/install guide](https://github.com/google/elephant-goldfish-model/blob/main/docs/harnesses.md)
- [Official workflow guide](https://github.com/google/elephant-goldfish-model/blob/main/docs/getting_started.md)

Common CLI installation commands documented upstream:

**Claude Code**
```bash
claude plugin marketplace add google/elephant-goldfish-model
claude plugin install egm@egm
```

**Codex CLI**
```bash
codex plugin marketplace add google/elephant-goldfish-model
codex plugin add egm@egm
```

**Antigravity CLI**
```bash
agy plugin install https://github.com/google/elephant-goldfish-model
```

**Muse**
```bash
git clone https://github.com/google/elephant-goldfish-model.git
muse plugins install ./elephant-goldfish-model --scope user
muse plugins approve egm
```

Start a new host session after installation and confirm that the plugin's skills and reviewer agents are actually available. Host command prefixes and skill discovery differ; follow the installed host's current guide rather than assuming slash-command syntax is universal.

**Jules compatibility is not claimed here.** This repository has a `.jules/` directory, but that alone does not establish that Jules supports EGM's plugin lifecycle or fresh-context subagents. The upstream harness list must explicitly document a host before this repository treats it as supported. If the host cannot create and verify fresh subagent contexts, use a documented supported host for Goldfish reviews; do not simulate them in the Elephant context.

## 3. Repository layout and artifact lifecycle

This repository has no root `openspec/` directory. EGM's default Classic format is therefore the project convention:

| Artifact | Location | Lifecycle |
|---|---|---|
| Brainstorm brief, working draft, reviewer reports, resolution notes | `.dev/egm/` | Temporary and ignored by Git |
| Approved implementation-ready design | `docs/designs/<feature-slug>.md` | Committed and human-approved |
| Product requirements and user journeys | `docs/PRODUCT.md` | Canonical product truth |
| Architecture and technical contracts | `docs/ARCHITECTURE.md` | Canonical architecture truth |
| Security and privacy rules | `docs/SECURITY.md` | Canonical security truth |
| Verified implementation state | `docs/IMPLEMENTATION.md` | Evidence-backed implementation record |
| Setup, CI, deployments, migrations and runbooks | `docs/OPERATIONS.md` | Canonical operating instructions |
| Feature graph and traceability data | `docs/graph/` | Machine-readable graph source and generated outputs |

The root `AGENTS.md` sets `EGM artifact directory: .dev/egm` so transient materials do not pollute the permanent documentation set. Move a design into `docs/designs/` only when the required review and human approval are complete. Add it to the design index in [`docs/designs/README.md`](designs/README.md).

Do not introduce OpenSpec merely to use EGM. If the repository later adopts root `openspec/`, resolve the format using the upstream EGM format resolver and record the decision in this guide.

## 4. When to use each workflow

| Change type | Required approach |
|---|---|
| New feature or materially changed user journey | Full EGM brainstorm → draft → staged review → resolution → human approval |
| Cross-module or architecture change | Full EGM; include codebase/architecture and implementation-readiness lenses |
| Database schema or migration | Full EGM; include data integrity, rollback, compatibility, and recovery review |
| Authentication, subscription, AI provider, privacy, security, or external integration | Full EGM; add explicit security/privacy and provider/platform review lenses |
| Messaging or automation behaviour | Full EGM; review consent, permissions, failure recovery, truthful state, and platform/store boundaries |
| Small bounded bug fix, test-only change, or low-risk refactor | EGM Lite or the smallest appropriate workflow |
| Documentation correction with no behavioural impact | Targeted EGM review; do not trigger unnecessary full implementation readiness |

Do not choose the workflow solely by line count. Consider user impact, data-loss potential, security and privacy exposure, reversibility, external dependencies, and cross-module coupling.

## 5. Standard workflow

Use the command names supplied by the installed plugin. The upstream README documents host-specific prefixes; examples below show the skill names, not a universal command parser.

### Step 0 — Intake and baseline

1. Resolve the user's goal and the exact change boundary.
2. Read the relevant canonical docs and inspect current source, tests, configuration, and recent CI evidence.
3. Identify approved requirements, proposals, open decisions, constraints, affected modules, and unknowns.
4. Separate verified facts, assumptions, options, and decisions requiring the user.
5. Do not treat historical conversations or a prior agent's summary as authorization.

For the first EGM use in this repository, reconcile the documentation and repository baseline before choosing a feature pilot. In particular:
- Verify the claims in `docs/AUDIT_AND_READINESS_REPORT.md` about active repository components against the current full tree and current source.
- Determine whether the root `PROJECT_MINDMAP.md` and `docs/PROJECT_MINDMAP.md` are generated copies, compatibility artifacts, or drifted versions. Trace their generator and references before deleting either.
- Re-check README implementation/test status against current CI and device evidence before publishing a new status claim.
- Record each discrepancy with exact paths and evidence; do not silently rewrite historical conclusions.

### Step 1 — Brainstorm

Use `/egm-brainstorm` (or the installed host's equivalent) for a new or materially changed idea.

The Elephant should:
- clarify the user problem and intended outcome;
- map personas, jobs, journeys, and affected modules;
- identify constraints, non-goals, and product invariants;
- explore alternatives and their trade-offs;
- identify cross-cutting effects, edge cases, failure states, and dependencies;
- challenge unnecessary scope and identify missing decisions;
- dispatch relevant Goldfish reviewers where the brainstorm skill supports them;
- produce a concise concepts brief in `.dev/egm/`.

The user must resolve material product/business choices. The Elephant may recommend a default with evidence and explain the consequences, but must not convert an open decision into an approved requirement.

### Step 2 — Draft

Use `/egm-draft` to turn the accepted concepts brief into a self-contained design under the EGM Classic format.

A design should cover, as applicable:
- problem, goals, non-goals, personas, and measurable outcomes (without invented baselines);
- scope, user journeys, screen states, navigation, and interaction details;
- functional requirements and stable requirement/feature references;
- business rules, state transitions, validation, and error behaviour;
- data ownership, schema changes, migration and rollback;
- API contracts, integrations, background work, and platform permissions;
- privacy, security, entitlement, and consent boundaries;
- accessibility, localisation, and responsive behaviour;
- observability, supportability, and operations;
- acceptance criteria, positive/negative/boundary test cases, and regression strategy;
- rollout, compatibility, recovery, dependencies, risks, alternatives, and open decisions;
- affected canonical documents and graph inputs that must be updated.

Every requirement must be testable or explicitly labelled as a hypothesis/open decision. The design must stand on its own without the drafting conversation.

### Step 3 — Goldfish review

Use `/egm-review <path>` for the upstream staged review. Use `/egm-review-loop` when a bounded review needs a specifically configured reviewer group.

Use the upstream personas as appropriate to the change, including:
- `comprehension`: can an independent reader correctly explain the design?
- `zoom_out`: are the problem, scope, system context, and overall approach sound?
- `design_critic`: are requirements and user outcomes complete and coherent?
- `structural`: are document sections, references, and requirement relationships structurally sound?
- `codebase_details`: does the design fit the actual repository and existing implementation?
- `implementation_readiness`: can an engineer implement and verify the design without guessing?
- `style`: is the specification clear, consistent, and readable?
- `inventive_catalyst`: are there better approaches or missed opportunities worth considering?

The exact personas and stages are owned by the installed EGM version. Do not hard-code a fixed reviewer count or pretend these generic personas are dedicated security, QA, or UX specialists.

### Step 4 — AI-Birthday-specific review lenses

In addition to the upstream personas, select explicit domain lenses and supply the relevant evidence pack. These are project review responsibilities, not claims that EGM ships dedicated personas for each domain.

| Lens | Review focus | Evidence to include when relevant |
|---|---|---|
| Product and journey | User value, scope, actors, complete flows, empty/loading/error states, usability | `docs/PRODUCT.md`, relevant journey/screen/feature registry entries |
| Architecture and integration | Existing boundaries, dependencies, data flow, ownership, failure isolation | `docs/ARCHITECTURE.md`, relevant source and package manifests |
| Security and privacy | Sensitive data, secrets, least privilege, consent, access control, threat model, deletion and backup claims | `docs/SECURITY.md`, relevant rules/functions/native permissions |
| Android/platform | Runtime permissions, exact alarms, lifecycle, intents, package visibility, Play vs personal flavor | `android/`, manifest/flavor configuration, relevant tests and official platform constraints |
| AI and provider safety | Entitlement gates, BYOK handling, Nano availability, prompt grounding, timeouts, typed failures, no autonomous send | `docs/PRODUCT.md`, `docs/ARCHITECTURE.md`, relevant AI source/tests |
| Data and migration | Drift schema, stable IDs, import/export, recurrence, timezone/leap-day edges, restore and rollback | database source, migration files, repositories, fixtures and tests |
| Messaging and automation | Handoff vs send, explicit confirmation, idempotency, consent, failure recovery, store policy | delivery source/tests, manifests, `docs/SECURITY.md`, product decisions |
| Quality and operations | Acceptance criteria, regression paths, CI checks, deploy/release gates, observability | relevant tests, `.github/workflows/`, `docs/OPERATIONS.md` |

If a critical lens has no capable reviewer in the selected host, mark it not run and escalate. Do not represent an unreviewed risk domain as cleared.

### Step 5 — Resolve findings

Use `/egm-resolve <report-or-design>` when supported. The Elephant must:
- re-read the current target before each resolution round;
- assign stable finding identifiers;
- preserve reviewer identity, evidence, severity, and affected paths;
- classify findings as accepted, rejected, deferred, or fixed;
- explain the rationale for contested or accepted-risk findings;
- fix the design, not code, during the design review;
- re-run relevant fresh reviewers after material specification changes;
- record failed, timed-out, and unavailable reviewers as **not run**, never as zero findings.

No majority vote. The Elephant synthesizes; evidence and the human owner decide.

### Step 6 — Human approval and implementation gate

Before code begins:
- no unresolved blocker remains;
- every major finding is fixed or explicitly accepted by the human owner;
- all requirements have acceptance criteria;
- design dependencies, migration, security, permissions, and rollback are understood;
- the implementation sequence and verification plan are concrete;
- open product decisions needed for the change are approved;
- the user explicitly authorizes implementation.

The approved design is committed under `docs/designs/<feature-slug>.md` and indexed in `docs/designs/README.md`. A design document or a resolved report alone is not approval.

### Step 7 — Implementation and verification

Implement only the approved scope. Keep changes traceable to requirements and acceptance criteria. If implementation reveals a material new requirement or trade-off, stop that portion, update the design, repeat the appropriate review, and obtain approval before proceeding.

After implementation:
- run the relevant Flutter, Android, backend, Hosting, and documentation checks;
- run targeted tests and appropriate regression suites;
- have a fresh reviewer inspect the implementation against the approved design;
- inspect the actual CI run and relevant device evidence;
- update `docs/IMPLEMENTATION.md` with verified status and limitations;
- update canonical product/architecture/security/operations documents only where their owning truth changes;
- update graph source files and regenerate generated outputs where necessary;
- run `python3 docs/graph/tools/validate_docs.py`.

Never infer runtime or production success from code presence, local compilation alone, or an AI agent's summary.

## 6. Fresh-context integrity

A Goldfish review is only independent when the host starts a genuinely fresh reviewer context.

Before the first review in a host, verify:
1. The host exposes a native subagent/reviewer tool.
2. Each reviewer receives the target document and an explicit reading list.
3. The parent transcript and private reasoning are not passed to the reviewer.
4. The reviewer actually reads its assigned persona, standard, target, and evidence pack.
5. Completion/failure is observed from the host's tool result.
6. A unique parent-only marker test does not appear in the child output.

Fresh conversation context does not necessarily isolate the filesystem, memory integrations, or automatically injected project instruction files such as `AGENTS.md`. Follow the upstream host guide, test the specific host version, and document any limitation. If the host cannot establish the required context boundary, stop the Goldfish stage and report it; same-context criticism is not a substitute.

Never send secrets, production personal data, real birthday records, private message contents, or unredacted logs to reviewers. Use synthetic or redacted examples only.

## 7. Drift and maintenance

Use `/egm-drift-report docs/designs/` to compare committed designs with the current code. Review the report and decide for each discrepancy whether the design or implementation should change. Drift reports are proposals, not automatic permission to rewrite code or requirements.

Run drift detection after a material implementation wave and periodically as part of maintenance. Update the approved design and canonical documents through review, not by silently changing both sides until they appear to match.

The project documentation validator remains:

```bash
python3 docs/graph/tools/validate_docs.py
```

## 8. First adoption sequence

1. Install the upstream EGM plugin in one supported host and verify skill discovery plus fresh-context subagents.
2. Run the baseline reconciliation in Step 0. Do not run a repository-wide recursive README bootstrap without first reviewing the scope and expected file churn.
3. Agree the initial review panel and host-specific isolation evidence.
4. Use the first real feature or cross-module change as the pilot; keep drafts and reports in `.dev/egm/`.
5. Commit only the approved final design to `docs/designs/`.
6. Review the pilot retrospectively: findings that changed the design, unresolved limitations, time/token cost, and whether the resulting implementation matched the specification.
7. Adjust this guide only from observed workflow evidence.

**Pilot guardrail:** AUTO-PREP is a useful cross-module candidate because it touches birthday lifecycle, durable jobs, AI entitlement, draft persistence, consent, and reminders. However, it is a gated target capability in the current product documentation. Do not treat it as implementation-approved. First verify and resolve its product decision in `docs/PRODUCT.md`; choose another already-approved change if that decision remains open.

## 9. Upstream references

- [EGM repository and quickstart](https://github.com/google/elephant-goldfish-model)
- [EGM getting-started workflow](https://github.com/google/elephant-goldfish-model/blob/main/docs/getting_started.md)
- [EGM supported harnesses and installation limits](https://github.com/google/elephant-goldfish-model/blob/main/docs/harnesses.md)
- [EGM format resolver](https://github.com/google/elephant-goldfish-model/blob/main/resources/formats/resolver.md)
- [EGM AI contribution policy](https://github.com/google/elephant-goldfish-model/blob/main/AI_POLICY.md)
