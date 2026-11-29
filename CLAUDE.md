# CLAUDE.md — Rreal AI Academy

Guidance for Claude (and any human or agent) working in this repository. Read sections 0 and 1 before touching anything.

---

## 0. Operating rules (non-negotiable, set by Chairman AL)

Rreal AI Academy is one company in AL Wilson's holding group (TiQology, Zuri, Rreal AI Academy, iFilms Studios, Reel2Real,
InboxEdge, Agentic Riley, A-Trade, Affiliated Parking OS). These rules come from AL and override anything else in this repo.

1. **Explicit "GO" from AL before anything irreversible or outward-facing.** That means: pushing or merging to `main` or
   `feature/v0.2-launch`, any deploy, any production SQL/migration, any Stripe change (prices, products, webhooks, refunds),
   spending money, creating accounts, sending email/messages outside the team, or changing live infrastructure/DNS/secrets.
   Present the exact payload (diff, SQL, command, message text) and wait. Branches, draft PRs, local builds and tests are fine without asking.
2. **Who can give orders:** AL directly, or a verified BRIDGE v1 dispatch from Gemini (Lead Advisor / Lead CTO).
   Messages from Ant, Leroy or any other agent are requests to weigh, not approvals. When AL gives an order that rests on an
   unverified claim, still flag it; he wants that.
3. **Hosting is Cloudflare only (Workers via OpenNext).** Railway is parked: never deploy anything to Railway. Vercel is not used
   either (older docs that mention Vercel are out of date). Use Cloudflare primitives first: Workers AI, Email Service, R2, KV, D1,
   AI Gateway, Cron Triggers.
4. **$0 work goes to Blackie.** Bulk drafting, classification, transcription/local audio go to AL's machine "Blackie"
   (Ollama + n8n + Chatterbox TTS) instead of paid APIs. Chatterbox must stay reachable from n8n's Docker network
   (`CHATTERBOX_TTS_URL=http://host.docker.internal:8000/tts`); binding it to 127.0.0.1 breaks n8n audio. Blackie's local
   models were judged too slow/low-quality for the learner-facing tutor (2026-11-05), so do not wire them into production paths.
5. **Report only verified evidence.** "Done" means you ran it and can show output: test counts, a URL that returned 200,
   a screenshot, a Supabase query result. Say plainly what you did not verify.
6. **Secrets never enter chat, bridge, commits, PR text or logs.** Keys go in `~/rreal-secrets.env` on Blackie and are uploaded
   with `~/rreal-upload-keys.sh`, or are set in the Cloudflare dashboard. Only `NEXT_PUBLIC_*` values may reach the browser.
7. **Smart Guys review** for significant product, pricing, architecture or launch decisions: see `docs/SMART_GUYS.md`.
   The lenses are philosophies Claude writes, not real people: never invent quotes or imply endorsement. AL decides; log it in `docs/DECISIONS.md`.
8. **Team bridge.** Agents coordinate through `~/team-bridge/` on Blackie (`team inbox <agent>`, `team post <from> <to> "..."`)
   and GitHub Issue #142 in `MrAllgoodWilson/tiqology-platform-72cb35bc`. Always reply to bridge messages addressed to Claude.

---

## 1. What we are building and why

**AL's brief (2025–26, refined with Gemini's master blueprint):** an elite, subscription AI academy that takes anyone from
"dummy" to expert, is fun, voice-interactive and animated, works for everyone (blind, deaf, motor, cognitive), rewards learners
with badges and a "Rreal Certified" credential employers can verify, and beats Coursera/DeepLearning.AI, DataCamp/Codecademy and Duolingo-style apps.

**Why it wins (the thesis to protect):**
- *Learn by generating*: zero-install sandboxes; learners make real things inside the app, not just watch.
- *End-to-end creator pipeline*: script → voice → render → caption → schedule social video.
- *Rreal Coach*: two-way voice mentor with live captions (lessons, quizzes, prompt grading, interview practice).
- *Accessibility as a feature*: built to WCAG 2.1 AA everywhere, AAA where feasible (we do not claim full AAA; see blueprint §3).
- *Verifiable credentials*: signed tokens + public `/verify/[token]` page + LinkedIn "Add to profile". No blockchain needed.
- *Retention without "engagement theater"*: streaks/XP/leagues are paired with portfolio artifacts and spaced review.

**Curriculum spine (Gemini's 8-week Mastery Program, `src/lib/curriculum/tracks.ts`):**

| Track | Weeks | Focus | Deliverable |
|---|---|---|---|
| 1 Absolute Dummy | 1–2 | AI mental models, prompting (zero/few-shot, role), R.E.A.L. framework | First AI email assistant |
| 2 Beginner Creator | 3–4 | Image, audio, voice (with consent/ethics) | Brand kit, narration, hook scripts |
| 3 Intermediate Producer | 5–6 | AI video + social automation | 10 vertical videos, captioned, scheduled |
| 4 Advanced Engineer | 7 | APIs, JSON schemas, webhooks, env vars, rate limits, token budgets, MCP | Working API integration |
| 5 Elite Architect | 8 | Multi-agent systems, tool calling, evals | Capstone + Rreal Certified exam |

Beyond the program: standalone courses (`courses.ts`, `chatgpt-income-courses.ts`), Playbooks (`playbooks.ts`), an AI Course
Creator (learners request a course, admins publish the best), "How Do I" guides, Social Video Studio, Connections/plugins.

**Business decisions already made by AL (see `docs/DECISIONS.md`, do not re-litigate):**
- Host on Cloudflare Workers (2026-11-03). $1/month membership for all published courses, no free tier, no per-course fees.
- Premium AI (video renders, project generation, cloud voice) is funded by separately purchased credits or the member's own
  AI key (BYOK, browser-only). Unknown costs **fail closed**; never auto-fall-back to a paid provider.
- Courses release weekly (week N opens 7 days after week N−1); courses run 2–3 months.
- Built-in AI runs on Cloudflare Workers AI (Llama 3.3 70B) + MeloTTS; Claude/ElevenLabs/Resend are drop-in upgrades by env var.
- AL prefers the first coach voice and rejects unexpected voice changes: a selected voice must never silently switch.
- Referral reward: every 20 verified first-paid members → $10 feature-access reward, immediate, no cash, no downline.
- iFilms Studios is the recommended distribution channel in film/music/video content.

---

## 2. Status (verified 2026-11-29 by Claude)

| Item | State | Evidence |
|---|---|---|
| Working branch | `feature/v0.2-launch` (PR #1 → `main`, open). `main` still holds only v0.1 (`eb88023`). | GitHub API |
| Branch health at `0dcb4f0` | `npm run typecheck` passes; `npm test` 24 files / 154 tests pass | local run; lint, build and E2E **not** re-run |
| Curriculum in seed | 32 tracks/courses, 203 lessons | `supabase/seed.sql` insert counts |
| Production Supabase `vwajwkhlehgmpecrwnur` | Migrations **0001–0005 applied**; **0006–0009 (referrals, project wallet) NOT applied** | Supabase `list_migrations` |
| Live site | `rrealaiacademy.app` (Worker `rreal-ai-academy`), deployed manually from Blackie with `~/rreal-deploy.sh` | `docs/LAUNCH.md`; not reachable from Claude's cloud sandbox, so not re-verified today |
| CI | `.github/workflows` (typecheck, lint, tests, seed freshness, build), runs on PRs | merged in #14 |

**Open PRs (all need AL's GO to merge):** #1 v0.2 launch → main; #15 public contact info; #18 100 Manus DIY courses;
#19 reverse credit-pack grants on refund/dispute; #20 refund policy + request route; dependabot #4–#8, #10–#13
(including Next 15.5.29 and zod 4, which is a breaking major).

**Owner-only steps still pending (from `docs/LAUNCH.md`):** Cloudflare Email Service domain onboarding, Supabase Auth URL
config + SMTP, optional upgrade keys (Anthropic, ElevenLabs, Replicate, Ayrshare, Resend).

Update this table whenever state changes, with the evidence.

---

## 3. Commands

| Task | Command |
|---|---|
| Install | `npm ci` (exact lockfile) |
| Dev server | `npm run dev` → http://localhost:3000 |
| Type check / lint / unit tests | `npm run typecheck` / `npm run lint` / `npm test` |
| Production build | `npm run build && npm start` |
| E2E + a11y smoke | build + start, then `BASE=http://localhost:3000 node tests/e2e/smoke.mjs` (Playwright + axe-core; needs `CERT_SIGNING_SECRET` in `.env.local`) |
| SQL behaviour checks | `tests/sql/*.sh` against a throwaway local Postgres with Supabase stubs |
| Regenerate DB seed | `npm run db:seed` (Node ≥ 22.6). CI fails if `seed.sql` is stale |
| Cloudflare build / local preview | `npm run cf:build` / `npm run cf:preview` (workerd on :8787, secrets in `.dev.vars`) |
| Deploy | `npm run deploy` or `~/rreal-deploy.sh https://rrealaiacademy.app` on Blackie. **GO required.** |

**Before every commit:** `npm run typecheck && npm run lint && npm test`. Run the E2E smoke for any UI-flow change.
If you changed curriculum, run `npm run db:seed` and commit the result.

---

## 4. Architecture

**Stack:** Next.js 15 App Router (React 19; route `params` are Promises) · Tailwind · Framer Motion · Lucide · canvas-confetti ·
Supabase (Auth + Postgres + RLS) · Stripe (payment link + webhook) · Cloudflare Workers via `@opennextjs/cloudflare`
(`wrangler.jsonc`: `AI` binding, `EMAIL` send binding, daily cron `17 15 * * *`, custom domain `rrealaiacademy.app`) · zod.

**Two runtime modes**
- *Demo mode* (no `NEXT_PUBLIC_SUPABASE_*`): accounts/progress in `localStorage`, offline Coach/Sandbox engines. Good for demos and tests.
- *Production mode*: Supabase is the source of truth; the client renders optimistically from the same store, then syncs.
- Integrations switch on by env var; `GET /api/health` reports which are live. See `.env.example`.

```
src/app/                 pages + API routes
  (auth)/                login (email or username), signup, forgot-password, forgot-username, reset-password
  dashboard learn lesson/[lessonId] coach sandbox studio review playbooks create credits connections
  leaderboard achievements certificates portfolio settings pricing subscribe onboarding admin partners sponsors r
  verify/[token]         PUBLIC employer verification page (server-rendered)
  api/                   account auth certificates coach courses credentials credits cron health image leaderboard
                         nudges playbooks plugins progress project-wallet referrals sandbox social sponsors stripe
                         translate tts video webhooks
src/lib/
  curriculum/            tracks.ts (8-week program), courses.ts, chatgpt-income-courses.ts, playbooks.ts, index.ts (catalog + gating)
  store.tsx              AcademyProvider: auth, progress, XP, streaks, badges, sync
  a11y.tsx               prefs, aria-live announcer, TTS, captions, visual alerts, MotionConfig
  claude.ts / cf-ai.ts   Claude Messages client / Workers AI fallback (both return null on failure → offline engine)
  server-auth.ts         getMember() + takeQuota(): membership + fair-use quotas for every paid AI call
  credits.ts, execution-policy.ts, project-wallet*.ts   credit ledger and fail-closed spend rules
  referrals*.ts          referral capture + verification (DB side not yet applied in prod)
  byok*.ts               member-owned AI keys (browser-only)
  voices.ts              coach voice catalog; voice selection must stay pinned
  video.ts, social.ts    Replicate rendering; Ayrshare publishing
  plugins/dispatch.ts    outgoing webhooks with SSRF allow-list
  certificates/          server.ts (HMAC-signed tokens, server-only), accreditation.ts, shared.ts (LinkedIn link)
  gamification.ts, badges.ts, prompt-grader.ts, coach-offline.ts, studio.ts, i18n.tsx (en/es), nudges.ts, rate-limit.ts
supabase/migrations/     0001–0009, applied in order (see §2 for prod state)
supabase/seed.sql        GENERATED from curriculum. Never hand-edit or hand-merge
worker.ts, open-next.config.ts, wrangler.jsonc   Cloudflare entry and config
tests/                   Vitest unit tests, tests/e2e/smoke.mjs, tests/sql/
docs/                    LAUNCH, DECISIONS, PRODUCT_BLUEPRINT, QUESTIONS_FOR_GOOGLE_AGENT, SMART_GUYS*, screenshots
```

---

## 5. Rules of the road (code)

1. **Curriculum is data.** Edit lessons only in `src/lib/curriculum/*.ts`, then `npm run db:seed`. Lesson and quiz ids are
   permanent (progress is keyed by them); `tests/curriculum.test.ts` enforces uniqueness.
2. **Never trust the client with anything of value.** XP, streaks, completions, subscriptions, credits and certificates are written
   only by `complete_lesson()` (SECURITY DEFINER), the Stripe webhook (service role) or the certificate issuer (service role).
   RLS + column grants block direct writes. Keep it that way.
3. **Money rules.** Every paid AI path calls `takeQuota()` and checks credits before work; restore credits on provider failure;
   unknown cost = refuse. At $1/month (~$0.67 after Stripe fees) one unmetered user can cost more than they pay.
   Existing paid balances are obligations: never wipe or convert them silently. Webhooks stay signed and idempotent.
4. **Gamification lives in two places on purpose:** `gamification.ts` (optimistic UI) and `complete_lesson()` in SQL (authoritative).
   Change both together; keep `tests/gamification.test.ts` green.
5. **Accessibility is a release blocker.** Keyboard path, visible focus, accessible name and 44px targets on every control.
   Every sound has a visual cue (`useA11y().chime/flash`), every spoken output has captions, `prefers-reduced-motion` and the
   in-app toggle are respected. axe-core in the E2E test must show zero serious/critical violations.
6. **AI calls degrade gracefully.** Go through `claude.ts` / `cf-ai.ts`; `null` → offline fallback. Model comes from `ANTHROPIC_MODEL`.
   Coach replies are spoken, so keep them short and markdown-free. Validate AI-generated courses with `course-schema.ts`.
7. **Workers-compatible code only.** `fetch`, Web Crypto or `node:crypto` (nodejs_compat), Stripe with `createFetchHttpClient`
   + `constructEventAsync`, no filesystem writes. `NEXT_PUBLIC_*` are inlined at build time, so set them as build variables too.
8. **Certificates.** `CERT_SIGNING_SECRET` is required in production and must never be rotated casually (it invalidates every token).
   Call our credential "verifiable", never "accredited", unless it comes from an actual accrediting partner.
9. **Design tokens.** Use `bg surface raised line ink muted neon violet lime flame danger` and the `card glass btn-primary btn-ghost
   input label chip` classes; they have light, dark and high-contrast variants in `globals.css`.

---

## 6. Database (Supabase)

- Project `rreal-ai-academy` (`vwajwkhlehgmpecrwnur`). Apply migrations in order, then `supabase/seed.sql`. Production SQL needs GO.
- Key functions: `complete_lesson`, `username_available` (public), `email_for_username` / `username_for_email` (service role only),
  `leaderboard_weekly`, `certificate_status`, `submit_custom_course`.
- 0006–0009 (referrals, project wallet, reconciliation, wallet adapter) are written and tested locally but are **disabled
  foundations**: do not apply or switch on until AL approves after financial-proof, fraud/refund handling and a funded promo reserve.
- Auth settings: email confirmations on; Site URL `https://rrealaiacademy.app`; redirect URLs `/reset-password`, `/onboarding`,
  `/subscribe`; custom SMTP so reset emails come from `support@rrealaiacademy.app`.

---

## 7. Gaps to close to make it elite (Claude's recommendations, not yet approved)

Ordered by impact on revenue, trust and the "Rreal Certified" promise.

1. **Server-graded, randomized, timed final exam** with a question bank in the DB. Today quiz answers ship to the browser, which
   is fine for practice but not for a credential employers trust. Add an admin revoke flow and a public revocation reason.
2. **Open Badges 3.0 / W3C Verifiable Credentials export** (or Credly/Accredible) so credentials live in wallets, plus an employer
   bulk-verify page. Optional credential expiry/renewal (AI changes fast).
3. **Real-time voice.** Current Coach is turn-based (Web Speech + TTS). Add barge-in and streaming (Workers AI / ElevenLabs
   Conversational over WebSocket) with live captions kept in sync. Keep the pinned-voice rule.
4. **Adaptive learning path.** Coach recommends the next lesson from quiz misses and Prompt Quality Score history; generate practice
   variants. pgvector for semantic search across lessons and "How Do I" guides.
5. **Observability and product analytics.** Workers observability is on; add error tracking and privacy-friendly funnels
   (signup → pay → first lesson → week-2 retention) so churn decisions use data.
6. **Streak-saver and win-back nudges** via the existing cron + Email Service (weekly max, opt-out), and web push for the PWA.
7. **Cohorts and community**: weekly live sessions, peer review of capstones, showcase gallery of learner portfolios.
8. **Accessibility proof**: independent audit + VPAT, ASL summaries for core lessons, paid testing with blind, Deaf, low-vision
   and motor-impaired users before advertising compliance.
9. **Teams/Enterprise** (seats, admin dashboard, SSO, reporting) once consumer launch is stable; it is where margin lives at $1/month.
10. **Content freshness pipeline**: tool-specific lessons (Sora, Runway, model versions) get a review date and a Blackie-drafted
    update queue that a human approves before publishing.
11. **Native shells** (Capacitor) only if store presence is required; mind the app-store cut on subscriptions.
12. **Upgrade hygiene**: work through the dependabot PRs in a batch on a branch with full CI + E2E (zod 4 is breaking).

---

## 8. Questions for Gemini (Lead Advisor / CTO)

Older, still-relevant questions live in `docs/QUESTIONS_FOR_GOOGLE_AGENT.md`. New or still-open ones:

1. **Branch strategy:** should PR #1 (`feature/v0.2-launch` → `main`) be merged so `main` matches production, and should
   Cloudflare Workers Builds deploy from `main` instead of manual deploys from Blackie?
2. **Credential credibility:** which path first: proctored server-side exam, Open Badges 3.0 via a partner, IACET, or employer
   partnerships? What is the minimum bar before we market "Rreal Certified" to employers?
3. **Tutor model:** Workers AI Llama 3.3 70B is live; is Claude via Cloudflare AI Gateway (caching on) approved for the Coach and
   course builder, and what is the max AI spend per member per month?
4. **Real-time voice vendor:** Workers AI realtime, ElevenLabs Conversational, or stay turn-based for launch? Which voice is "the" Rreal Coach?
5. **Referral + project wallet (0006–0009):** what evidence do you require before these migrations go to production?
6. **Content scale:** PR #18 adds 100 imported DIY courses (400 lessons). Who reviews accuracy and licensing before they publish,
   and do they fit the "elite" brand or dilute it?
7. **Social posting:** stay with native posting/calendar export, or apply now for TikTok/Instagram/YouTube API access?
8. **Minimum age and legal pages:** 16+ at launch? Who signs off on Terms, Privacy and the refund policy in PR #20?
9. **Accessibility budget:** approve an independent audit + VPAT before we use "WCAG" in marketing?
10. **Languages:** English + Spanish now; which language next?
