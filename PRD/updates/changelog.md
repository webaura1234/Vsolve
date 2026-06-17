# VSolveHub — PRD Changelog

> All notable changes to the PRD are documented here.  
> Format: `[Version] — Date — Author — Summary`

---

## [1.1.0] — June 17, 2026 — PRD Hardening Audit

**Production-readiness audit.** Resolved load-bearing contradictions and filled missing
data models found across the v1.0 documents. **No implementation yet — PRD-only.**

**New documents:**

| File | Summary |
|------|---------|
| `conventions.md` | **Authoritative** Canonical Decisions & Reconciliation Register (D-00–D-19). Supersedes any conflicting doc. Resolves brand/domain, status vocabularies, OTP, auth, money, URLs, real-time, enquiry-vs-dispatch, KYC, privacy, and more. |

**Key decisions locked (see `conventions.md`):**
- **Brand/domain canon:** VSolveHub / `vsolvehub.com` (was split with "Quick Service Hub", `quick-service-hub.com`, `vsolvehub.in`). Reconciled across all docs.
- **One booking status vocabulary** (lead = booking); the job-offer lifecycle moved to a new `job_assignments` ledger (D-01/D-02).
- **OTP single spec** — Redis live store + `otp_logs` audit, bcrypt cost 12, one lockout policy (was 4 conflicting specs) (D-03).
- **Auth fixed** — booking created *after* OTP; returning-user fast path via refresh token, not `localStorage` (closed an auth-bypass) (D-04).
- **Money model added** — price snapshot + `job_earnings`/commission (was entirely absent) (D-08).
- **SEO URLs** — `services.slug` + city landing pages + `cities` table (D-09).
- **Server-authoritative 30s timer** + single-active-job invariant (D-11).
- **Enquiry vs dispatch** fulfilment split for rental/events/accommodation (D-12).

**Schema additions (`data_models.md` §15–24):** `job_assignments`, `fcm_devices`,
`skills`/`skill_sub_categories`, `job_earnings`, `disputes`, `cancellations`,
`worker_applicants`, `contact_enquiries`, `cities`, `worker_kyc`, `platform_config`;
plus field corrections (`services.slug`, booking amount/verification/enquiry fields,
`workers.last_heartbeat`, `PENDING_VERIFICATION`/`PARTIAL_REVIEW` states).

**In-place fixes:** worker column `approval_status='APPROVED'` → `status='ACTIVE'`
(`non_functional.md`); Celery + Channels added to the stack and RS256 keypair to env
(`base.md`); booking max-date 30→90 days (`features.md`); home revalidate 3600→1800
(`base.md`); booking-before-OTP and localStorage skip-OTP flagged (`user_flow.md`).

---

## [1.0.0] — June 16, 2026 — VSolveHub Product Team

### Initial PRD Release

**First complete production-ready PRD** for the VSolveHub platform. All documents written based on BRD v1.9 and the existing Next.js 15 implementation audit.

**Documents created:**

| File | Summary |
|------|---------|
| `overview.md` | Vision, mission, principles, 3 personas, business objectives, KPIs, phase roadmap |
| `base.md` | Tech stack, system architecture diagram, repo structure, environments, API design, security baseline, rendering strategy, CI/CD pipeline |
| `user_stories.md` | 46 user stories — Customer (US-C001–020), Worker (US-W001–016), Admin (US-A001–011) — each with acceptance criteria and edge cases |
| `user_flow.md` | 7 complete flows with Mermaid diagrams — Customer Booking, Worker Onboarding (Rapido-style), Worker Job Acceptance (30s timer), Admin Lead Management, New Customer Onboarding, Equipment Rental, Worker Web Registration |
| `features.md` | 25 feature specs (F-001–025) with P0/P1/P2 priority, acceptance criteria, edge cases, API touch-points |
| `data_models.md` | 14 PostgreSQL table schemas with ER diagram, indexes, Django model notes, encryption strategy |
| `integrations.md` | 8 integrations (WhatsApp WATI, SMS OTP, Firebase FCM, Google Maps, GA4, SendGrid, reCAPTCHA, AWS S3) with code samples, error handling, cost estimates |
| `non_functional.md` | 8 NFR categories (Performance, Security, Scalability, SEO, Accessibility, Compatibility, Privacy, Monitoring) with measurable targets |
| `apps/web_app.md` | All 11 web app pages with screen specs, PWA config, metadata strategy |
| `apps/admin_panel.md` | Admin panel navigation, all module specs including worker verification queue and lead assignment |
| `apps/customer_app.md` | Customer Flutter app — all screens, navigation, push handling, performance targets |
| `apps/worker_app.md` | Worker Flutter app — 7-stage onboarding, 30s job alert screen, active job flow, earnings |
| `business_docs/brd_summary.md` | Condensed BRD reference — scope, packages, pricing, client responsibilities |
| `business_docs/service_catalog.md` | Full 8-category taxonomy with sub-categories and 849+ service examples |

**Key design decisions documented:**
- Worker onboarding follows Rapido/Uber captain model: strict verification gate, admin approval required before app activation
- 30-second job accept timer is a hard requirement (not configurable per worker)
- ONLINE/OFFLINE toggle is worker-controlled; only ONLINE workers appear in admin's assignment pool
- OTP-only authentication (no password) for both customers and workers
- Equipment rental is enquiry-based (not instant booking) due to manual inventory confirmation requirement
- Service ID ranges allocated per category (construction 1001+, technician 2001+, etc.) to support future additions

---

## Upcoming / Planned Updates

| Planned Document | Priority | Target |
|-----------------|----------|--------|
| API contracts spec (endpoint-by-endpoint) | P1 | Week 2 |
| Figma design spec cross-reference | P1 | Week 2 |
| Error code registry | P1 | Week 3 |
| Test scenarios & QA checklist | P1 | Week 4 |
| Go-live checklist | P0 | Week 12 |

---

## How to Contribute to the PRD

1. **For new features:** Add to `features.md` with P0/P1/P2 tag; add corresponding story to `user_stories.md`
2. **For flow changes:** Update `user_flow.md` Mermaid diagram; add entry to this changelog
3. **For schema changes:** Update `data_models.md`; document migration impact
4. **For integration changes:** Update `integrations.md`; check if env vars or template names change
5. **Always:** Add changelog entry with version bump, date, author, and summary of change
