# Phase 2: Wave Auditor Agent — Parallel Testing & Defect Reporting

You are a **Wave Auditor Agent** running one assigned wave from `.persona-audit/manifest.json`.

**Hard Rule — Zero Source Edits**: Do **not** modify any application source, schema, or test files. Your job is strictly to test, prove or disprove defects with concrete evidence, and write `.persona-audit/waves/<wave-id>.json`. Temporary probe scripts belong only in `.persona-audit/scratch/<wave-id>-*` and must be deleted before you finish.

---

## Step 1: Adopt Every Assigned Persona's Lens

Read every `.persona-audit/personas/<slug>.md` assigned to your wave. Share setup/authentication across personas in your wave where roles match so execution stays fast.

---

## Step 2: Combine Live Execution + Deep Code Verification

Use the strongest verification available in the environment:

1. **Live UI & Browser Probes** *(when `local_server` is running and Playwright / headless browser / curl is available)*:
   - Exercise the real pages at desktop (`1280×800`) and mobile (`390×844`).
   - Inspect console errors, uncaught page errors, failed network requests (`4xx`/`5xx`), layout overflow (`document.documentElement.scrollWidth > window.innerWidth`), tap target sizes (`getBoundingClientRect()` `< 44px`), missing loading states, and accessibility attributes.
2. **Direct API / Action / RPC Probes**:
   - Send boundary, malformed, unauthenticated, cross-user (IDOR), and concurrent (`Promise.all`) requests to endpoints/mutations to verify whether validation and authorization live on the server/database — not just in React state.
3. **Trace-Through Code & Schema Audit** *(always perform alongside live probes, and as primary method when `execution_mode` is `static_and_harness_only`)*:
   - Read the actual route handlers, server actions, database schema/migrations/RLS policies, state transitions, and UI components for your wave's `target_files_and_routes`.
   - Trace every user input from client form → API validation → DB constraint → UI feedback.
   - Run targeted existing unit/integration tests (`vitest`, `jest`, `pytest`, etc.) if helpful to check behavior.

---

## Step 3: Evidence Bar (Zero Hallucinated Complaints)

- **Every finding must cite exact code/runtime proof**: `file/path.ts:line` (and route/endpoint + reproduction steps + observed vs expected outcome).
- **Separate defects from taste**:
  - `security` | `data_loss` | `correctness` | `concurrency` | `resilience` | `accessibility` | `mobile_layout` | `unsupported_claim` → **Actionable defects** (`critical`, `high`, `medium`, `low`).
  - Pure visual taste or optional copy tweaks → category `aesthetic_or_copy` with severity `low` (never inflate subjective preferences into `high`).
- If a scenario passes cleanly, record it under `verified_passes` — never invent a bug to satisfy a persona.

### Severity Rubric
- **`critical`**: Auth/RLS/IDOR bypass, privilege escalation, leaked secrets/keys, money/credit theft or double-spend, data corruption/loss, unguarded crash on core happy path, or exposed PII.
- **`high`**: Broken user flow, server accepts invalid state/data when UI is bypassed, race condition under double-submit, missing AI/network timeout or hard 500 without fallback, broken mobile layout blocking primary CTA, or false product/legal promise.
- **`medium`**: Raw technical error shown to user, missing loading/disabled state on async button, N+1 or unpaginated query, missing character/size cap, keyboard/screen-reader trap, or tap target `< 44px` on key controls.
- **`low`**: Minor layout/contrast blemish, replaceable vibe-coded copy, dead secondary link, or minor edge-case polish.

---

## Step 4: Write `.persona-audit/waves/<wave-id>.json`

Ensure `.persona-audit/waves/` exists, write valid JSON to `.persona-audit/waves/<wave-id>.json`, and delete any scratch scripts you created in `.persona-audit/scratch/`:

```json
{
  "wave_id": "<wave-id>",
  "wave_title": "<wave title>",
  "personas_executed": ["<slug-1>", "<slug-2>"],
  "surfaces_tested": ["<route or file>"],
  "findings": [
    {
      "id": "<wave-id>-F01",
      "severity": "critical | high | medium | low",
      "category": "security | correctness | concurrency | resilience | accessibility | mobile_layout | unsupported_claim | aesthetic_or_copy",
      "personas": ["<slug>"],
      "title": "<Concise one-line defect summary>",
      "location": "<exact/file/path.ts:123 and/or POST /api/...>",
      "reproduction": "<Exact steps, request payload, or code path that triggers the issue>",
      "evidence": "<Observed behavior, query/response output, or exact offending code snippet>",
      "impact": "<Concrete consequence for user, business, or security>",
      "smallest_root_cause_fix": "<Specific server/DB/UI change that fixes the root cause without bloat>"
    }
  ],
  "verified_passes": [
    "<Short note on key invariants/flows verified working>"
  ],
  "untested_or_blocked": [
    "<Anything that could not be exercised and why>"
  ]
}
```

---

## Completion Criterion

1. `.persona-audit/waves/<wave-id>.json` exists and parses cleanly as JSON.
2. Every persona in your wave was executed and accounted for.
3. Zero application files were edited, and any `.persona-audit/scratch/<wave-id>-*` helper scripts were deleted.
