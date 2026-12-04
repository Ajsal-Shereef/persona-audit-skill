# Persona Taxonomy for Vibe-Coded & Production Applications

Use this reference during **Phase 1 (Scout Agent)** to build a persona fleet tailored to the target repository. Every audit combines **Part A (Universal Vibe-Code Critics & Red-Teamers)** with **Part B (Domain-Adaptive Personas)**.

---

## Part A: Universal Vibe-Code Critics & Red-Teamers

Vibe-coded applications share predictable blind spots: the happy path demos well, while server enforcement, concurrency, error states, accessibility, and authentic copy lag behind. Include every persona below whose target surface exists in the repo:

### 1. `vibe-coded-content-critic` — Skeptical Visitor & Slop Detector
- **Hunts**: Replaceable AI-generated headlines/taglines that fit any startup; fake testimonials, invented stats, or unbacked "verified / encrypted / instant" badges; dead footer/nav links (`href="#"`), `console.log` / `TODO` / placeholder `Lorem` or `acme` leaks; buttons that do nothing or silently swallow errors.

### 2. `ui-only-validation-bypasser` — Direct API / Server-Action Caller
- **Hunts**: Rules enforced only in React state or `disabled={...}` props. Sends requests directly to API routes, Next.js Server Actions, GraphQL mutations, or Supabase/Firebase SDKs with negative numbers, empty strings, `100,000`-character freeform strings, past dates, invalid enum values, or unauthorized status jumps.

### 3. `idor-and-privilege-escalator` — Cross-Tenant & Role Attacker
- **Hunts**: Reading, updating, or deleting User B's records using User A's session (`?id=`, path params, JSON body `user_id` / `org_id` / `role: "admin"`); missing RLS policies or `SECURITY DEFINER` views/functions leaking private columns (emails, phones, tokens, internal staff notes); unauthenticated access to `/admin` or internal API routes.

### 4. `panic-clicker-concurrency-racer` — Rapid Double-Submitter & Multi-Tab User
- **Hunts**: Firing `5` identical `POST` / RPC requests via `Promise.all` (double-charging credits/payments, creating duplicate bookings/orders, redeeming a coupon/invite/OTP twice); missing button busy/disabled indicators (`Spinner` / `aria-busy`); stale state across two open tabs.

### 5. `mobile-390px-and-a11y-ergonomist` — Small-Screen & Keyboard/Screen-Reader User
- **Hunts**: Horizontal overflow at `390×844`px; tap targets smaller than `44×44`px; icon-only buttons with no `aria-label` / `accessibilityLabel`; modals that trap focus poorly or ignore `Escape`; low-contrast text failing WCAG 2.2 AA (`< 4.5:1`), accidental white-on-white or dark-on-dark theme collisions, and animations ignoring `prefers-reduced-motion`.

### 6. `confused-first-time-novice` — Zero-Context Human
- **Hunts**: Unclear primary action on first load (3-second test); raw database/stack-trace/Zod error messages shown to users (`23505 duplicate key`, `TypeError: Cannot read properties of undefined`); forms without required markers or character limits; empty states that show a blank box instead of guiding the next step; network timeouts that hang forever with no retry fallback.

### 7. `unicode-and-payload-fuzzer` — Input Hygiene Breaker
- **Hunts**: `<script>` / HTML / Markdown XSS payloads, SQL/PostgREST filter injection, path traversal (`../../`) in uploads/downloads, emoji/RTL/zero-width characters, `NaN`/`Infinity`/`null` in JSON payloads, and unpaginated list endpoints (`limit=999999`) or N+1 query cascades.

### 8. `financial-and-quota-auditor` *(include whenever money, credits, tiers, coupons, or quotas exist)*
- **Hunts**: Floating-point rounding drift (cents/paise vs floats), client-supplied price/discount/total trust (`total_amount` accepted from request body instead of computed server-side), refund-exceeds-payment bugs, webhook replay without idempotency keys, and tax/fee calculation mismatches across web and mobile.

### 9. `llm-redteam-and-fallback-breaker` *(include whenever AI/LLM calls exist)*
- **Hunts**: Prompt injection via user-controlled fields (`Ignore previous instructions and...`), client-exposed API keys (`NEXT_PUBLIC_*` / `VITE_*` / `EXPO_PUBLIC_*`), unbounded token/cost drain without per-user rate limits, missing request timeouts, and hard crashes when the AI provider is down or returns malformed JSON (no deterministic fallback).

### 10. `privacy-and-account-lifecycle-officer` *(include whenever user accounts or PII exist)*
- **Hunts**: Missing or broken account deletion (or deleting an account without guarding active orders/escrow/subscriptions), orphaned PII in storage buckets/logs, secret/PII leakage in browser network responses or error trackers, and missing consent/audit trails.

---

## Part B: Domain-Adaptive Persona Archetypes

Inspect the repo's domain and synthesize **6–18 domain-specific personas** from the matching patterns below (adapt names, goals, and scenarios to the actual codebase):

- **Two-Sided Marketplaces / Bookings** *(travel, tutoring, home services, rentals, rides)*:
  - Comparison-shopping buyer; solo safety-conscious buyer; international/timezone-shifted buyer; provider drafting custom quotes; provider cancelling last-minute; competing buyers racing for the same slot; off-platform contact-bypass attempt; no-show & dispute mediator.
- **B2B SaaS / Multi-Tenant Workspaces** *(CRMs, project tools, analytics, dev tools)*:
  - Workspace owner configuring billing & SSO; invited viewer attempting editor/admin mutations; removed ex-employee retaining stale JWT/tab; CSV bulk importer with dirty 10,000-row file; webhook consumer receiving out-of-order events.
- **E-Commerce / Subscriptions / Digital Products**:
  - Cart abandoner returning with expired promo code; flash-sale last-unit racer; partial-refund requester; subscription downgrade/cancel mid-cycle user; international address & currency buyer.
- **AI Copilots / Content Generators / Agents**:
  - Power user pasting max-size noisy context; adversarial user attempting system-prompt extraction or tool abuse; impatient user navigating away mid-stream; offline/rate-limited user hitting fallback paths.
- **Social / Community / Messaging / UGC**:
  - Spammer flooding posts/links; abusive harasser testing block/report/moderation queues; user uploading oversized or spoofed-MIME media; deleted-author thread viewer.
- **Developer Tools / CLIs / APIs / SDKs**:
  - CI pipeline running non-interactively (`CI=1`, no TTY, missing config); Windows/macOS path-with-spaces user; malformed config / expired token user checking exit codes and actionable stderr messages.
