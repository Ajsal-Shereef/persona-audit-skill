---
name: persona-audit
description: Multi-agent persona audit and remediation for vibe-coded applications. Use when asked to "persona audit", "audit this vibe-coded app", "stress-test with user personas", "find pre-launch bugs across roles", or run "/persona-audit". Dispatches a Scout agent to discover roles/surfaces and generate personas, a parallel wave of Auditor agents to test and log issues to PERSONA_AUDIT_REPORT.md, and a Fixer agent to remediate the codebase.
---

# Persona Audit — 3-Phase Multi-Agent Pipeline

Audits any web, mobile, API, or full-stack codebase — especially **vibe-coded** applications that look complete on the happy path while hiding broken edge cases, UI-only validation, IDOR gaps, race conditions, and template copy.

Run the pipeline across **three isolated agent phases** so discovery, adversarial testing, and code remediation never compete in the same context window:

```
Phase 1: Scout Agent (1 read-only agent)
   └─ Maps stack, roles, routes, mutations & state machines → writes .persona-audit/manifest.json + personas/*.md
Phase 2: Wave Auditor Agents (N parallel test agents, zero source edits)
   └─ Executes live UI/API/code probes per wave → writes .persona-audit/waves/wave-*.json → compiles PERSONA_AUDIT_REPORT.md
Phase 3: Fixer Agent (1 remediation agent)
   └─ Batches root-cause fixes + regression tests → runs project CI/test gate once → marks status in PERSONA_AUDIT_REPORT.md
```

## Guardrails

- **Target scope**: Honour any user-supplied route, module, URL, or `--audit-only` flag. When `--audit-only` (or "report only") is requested, stop after Phase 2.
- **Data safety**: Operate exclusively against local dev servers, ephemeral test stacks, or synthetic `@persona.test` accounts. Confirm with the user before mutating any shared staging or production database, and never email, SMS, or bill real external recipients.

---

## Phase 1 — Scout Agent (Surface & Persona Discovery)

Dispatch **one** general-purpose subagent (`Task` / `Agent` tool) with:
- The target path / URL from the user's request.
- The full instructions in [`references/scout-agent.md`](references/scout-agent.md) and [`references/persona-taxonomy.md`](references/persona-taxonomy.md).

**Phase 1 completion criterion**: `.persona-audit/manifest.json` and `.persona-audit/personas/<slug>.md` exist on disk; every user role, route/screen, write endpoint/RPC, AI endpoint, and payment/lifecycle transition discovered in the repo is assigned to at least one persona and grouped into `3–8` session-reusing waves.

---

## Phase 2 — Parallel Wave Auditor Agents (Test & Report)

1. If the app can run locally and `manifest.json` specifies a safe local start command (and nothing is already listening on its port), start the dev server in the background and record its PID for cleanup.
2. Read `.persona-audit/manifest.json`. In **a single parallel turn**, dispatch one general-purpose subagent per wave, passing each subagent:
   - Its wave object from `manifest.json` and the full text of its assigned `.persona-audit/personas/*.md` files.
   - The running local URL (if started) and test credentials/seed notes from `manifest.json`.
   - The full instructions in [`references/wave-auditor-agent.md`](references/wave-auditor-agent.md).
3. Wait for every wave subagent to write `.persona-audit/waves/wave-<id>.json`.
4. Consolidate all wave JSON files into **`PERSONA_AUDIT_REPORT.md`** at the project root:
   - Deduplicate overlapping findings that share the same root cause (crediting all personas that hit it).
   - Rank strictly: `CRITICAL` → `HIGH` → `MEDIUM` → `LOW`, separating `AESTHETIC / COPY` notes into their own appendix so functional and security defects lead.
   - Include a coverage table (personas run, surfaces exercised, waves passed/failed, and any blocked/untested states).

**Phase 2 completion criterion**: Every wave in `manifest.json` has produced `.persona-audit/waves/wave-<id>.json`, and `PERSONA_AUDIT_REPORT.md` lists every deduplicated finding with severity, exact `file:line` or endpoint/route, reproduction steps, evidence, and smallest root-cause fix. Stop here if the user asked for an audit-only run.

---

## Phase 3 — Fixer Agent (Codebase Remediation & Verification)

If `PERSONA_AUDIT_REPORT.md` contains `CRITICAL`, `HIGH`, or `MEDIUM` defects (and `LOW` defects that have clean, low-risk fixes), dispatch **one** general-purpose subagent with:
- Path to `PERSONA_AUDIT_REPORT.md` and `.persona-audit/manifest.json` (for test/typecheck/lint/migration commands).
- The full instructions in [`references/fixer-agent.md`](references/fixer-agent.md).

After the Fixer agent returns:
1. Stop any dev server PID started in Phase 2 and remove temporary scratch scripts inside `.persona-audit/scratch/` (keep `PERSONA_AUDIT_REPORT.md`; keep `.persona-audit/personas/` only if the user wants to commit reusable personas, otherwise clean up `.persona-audit/` or ask).
2. Present a concise summary to the user: persona & wave count, issues found by severity, issues fixed + tests added, verification command exit status, and any deferred items requiring product/human decisions.

**Phase 3 completion criterion**: Every actionable defect in `PERSONA_AUDIT_REPORT.md` is marked `FIXED` (with file paths and test coverage) or `DEFERRED` (with explicit reason requiring human input), and the project's typecheck, build, and test suite pass in a single final verification run.
