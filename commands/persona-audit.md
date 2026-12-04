---
description: Discover personas for this codebase, run parallel persona audit waves into PERSONA_AUDIT_REPORT.md, and remediate the findings.
argument-hint: [optional: target route, feature, URL, or --audit-only]
---

Invoke and follow the `persona-audit` skill end-to-end on this repository.

Target / arguments: $ARGUMENTS

Execute all three isolated agent phases unless `--audit-only` is specified in the arguments:
1. **Scout Agent**: Scan the repository architecture, roles, routes, API/DB mutations, AI routes, and test commands; generate tailored domain + vibe-code red-team personas under `.persona-audit/personas/` and wave plan `.persona-audit/manifest.json`.
2. **Parallel Wave Auditor Agents**: Launch all waves in parallel to test the application from each persona's lens (live UI/API probes + code/schema verification) without modifying source code, then compile `PERSONA_AUDIT_REPORT.md` at the project root.
3. **Fixer Agent**: Batch root-cause fixes and regression tests for the reported issues, run the project's test/typecheck/build gate once at the end, and update resolution statuses in `PERSONA_AUDIT_REPORT.md`.
