# Persona Audit Skill for Vibe-Coded Applications

A general-purpose **Claude Code / Agent Skill** that stress-tests any web, mobile, SaaS, marketplace, AI, or API codebase using a **3-phase multi-agent pipeline**:

1. **Scout Agent (Discover)** — Scans your codebase's stack, auth roles, routes, API/RPC mutations, AI endpoints, and state machines, then generates tailored **domain personas** + **vibe-code red-team critics** grouped into parallel waves (`.persona-audit/`).
2. **Wave Auditor Agents (Test & Report)** — Fans out parallel, read-only test agents (one per wave) that probe live UI, mobile `390×844` ergonomics, direct API/DB boundaries, concurrency races, and AI fallbacks, consolidating deduplicated findings into **`PERSONA_AUDIT_REPORT.md`**.
3. **Fixer Agent (Remediate & Verify)** — Dispatches a single remediation agent to fix root causes at the authoritative server/DB/UI boundary, add regression tests, and run your project's test/typecheck/build gate once at the end.

---

## Why Vibe-Coded Apps Need This

AI-generated ("vibe-coded") apps look polished on the happy path while hiding classic production traps:
- **UI-only validation** (`disabled` buttons with unguarded API routes / Server Actions / RPCs)
- **Broken access control & IDOR** (reading or mutating another user's records, missing RLS policies)
- **Panic-click race conditions** (`Promise.all` double-submits, duplicate orders/credits, missing spinners)
- **Fragile AI endpoints** (prompt injection, exposed `NEXT_PUBLIC_*` keys, no rate limits, 500 crashes when the LLM times out)
- **Mobile & accessibility gaps** (horizontal scroll on `390px` phones, `<44px` tap targets, raw DB errors shown to humans)
- **Template slop & unbacked claims** (fake badges, dead links, placeholder copy that erodes user trust)

Separating **Discovery → Parallel Auditing → Batched Remediation** across isolated subagent context windows prevents premature completion and merge conflicts while keeping token usage tight.

---

## Architecture

```mermaid
flowchart TD
    U["User runs /persona-audit"] --> S["Phase 1: Scout Agent (Read-Only)"]
    S -->|".persona-audit/manifest.json + personas/*.md"| W["Phase 2: Parallel Wave Auditor Agents"]
    W --> W1["Wave 1: Core UX, 390px Mobile & Slop Critic"]
    W --> W2["Wave 2: Multi-Role & Lifecycle Edge Cases"]
    W --> W3["Wave 3: Auth, IDOR & Direct API Bypass"]
    W --> W4["Wave 4: Concurrency Races, Quota/Money & AI Red-Team"]
    W1 & W2 & W3 & W4 --> R["Consolidated PERSONA_AUDIT_REPORT.md"]
    R --> F["Phase 3: Fixer Agent (Single Writer)"]
    F -->|"Root-cause fixes + regression tests + single CI gate"| D["Verified Codebase & Updated Report"]
```

---

## Installation

### Option 1: `skills` CLI (Claude Code, Cursor, Antigravity, Codex)
```bash
npx skills add Ajsal-Shereef/persona-audit-skill
```

### Option 2: Install script (Claude Code global or project-local)
```bash
git clone https://github.com/Ajsal-Shereef/persona-audit-skill.git
cd persona-audit-skill

# Install globally for all projects (~/.claude/skills & ~/.claude/commands)
./install.sh

# Or install into a specific project (.claude/skills & .claude/commands)
./install.sh --project /path/to/your-app
```

### Option 3: Manual copy
Copy `skills/persona-audit` to `~/.claude/skills/persona-audit` and (optionally) `commands/persona-audit.md` to `~/.claude/commands/persona-audit.md`.

---

## Usage

In Claude Code (or any agent supporting `SKILL.md`), either ask naturally or use the slash command:

```text
/persona-audit
```

### Scoped or Report-Only Runs
```text
# Audit and fix a specific flow or route
/persona-audit /checkout and /api/webhooks/stripe

# Generate personas + PERSONA_AUDIT_REPORT.md only (skip Phase 3 code changes)
/persona-audit --audit-only
```

Or in plain English:
> *"Run a persona audit on this vibe-coded app, report all issues, and fix them."*

---

## Repository Layout

```text
persona-audit-skill/
├── skills/
│   └── persona-audit/
│       ├── SKILL.md                          # Orchestrator skill & 3-phase completion criteria
│       └── references/
│           ├── scout-agent.md                # Phase 1: Codebase recon & persona/wave synthesis
│           ├── persona-taxonomy.md           # Universal vibe-code critics + domain archetypes
│           ├── wave-auditor-agent.md         # Phase 2: Parallel wave testing & JSON schema
│           └── fixer-agent.md                # Phase 3: Batched root-cause remediation & CI gate
├── commands/
│   └── persona-audit.md                      # Claude Code /persona-audit slash command
└── install.sh                                # One-step global or project installer
```

---

## Safety Defaults

- **Never mutates production**: Wave auditors run against local dev servers, test harnesses, or synthetic `@persona.test` accounts, and pause to ask if `.env` points to a shared production database.
- **Zero source edits during testing**: Wave auditor agents are strictly read/probe-only; all code edits happen once in Phase 3 through a single Fixer agent so parallel agents never clobber each other.
- **Authoritative fixes**: Server/DB validation first, UI feedback second, backed by automated regression tests.
