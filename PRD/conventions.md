# VSolveHub — Canonical Decisions & Reconciliation Register

> **Version:** 1.1 | **Last Updated:** 2026-06-17 | **Status:** Normative — Authoritative
>
> **Precedence rule:** This document is the single source of truth for cross-cutting
> conventions. **Where any other PRD document conflicts with this file, this file wins.**
> When you fix a conflicting doc, update it to match this register and remove the conflict.
>
> This register was produced by the v1.1 PRD audit, which found load-bearing
> contradictions and missing data models across the original 14 documents. Each entry
> below states the **decision**, the **rationale**, and the **documents it supersedes**.

---

## D-00 — Brand, Domain & Naming Canon

| Item | Canonical value |
|---|---|
| Product / platform brand | **VSolveHub** |
| Apex domain | **vsolvehub.com** |
| Marketing site | `https://www.vsolvehub.com` |
| Customer app subdomain (deep links/OG) | `https://app.vsolvehub.com` |
| Admin panel | `https://admin.vsolvehub.com` |
| API base | `https://api.vsolvehub.com` |
| Staging | `https://staging.vsolvehub.com` / `https://api-staging.vsolvehub.com` |
| CDN | `https://cdn.vsolvehub.com` |
| Booking reference prefix | `VSH-` (service), `VSH-R-` (rental/enquiry) |
| Email sender | `noreply@vsolvehub.com` / `alerts@vsolvehub.com` |

**Superseded:** every occurrence of "Quick Service Hub", `quick-service-hub.com`,
and `vsolvehub.in` is replaced by the VSolveHub / `vsolvehub.com` values above.
"Quick Service Hub" may remain **only** in `business_docs/brd_summary.md` where it
identifies the historical client/BRD origin, annotated as such.

---

## D-01 — One Booking Status Vocabulary (Lead = Booking)

A "lead" in the admin panel **is** a booking row. There is exactly **one** booking
status enum. Admin-only concepts (`NEW`, `VIEWED`, `SPAM`, `CLOSED`) become flags/
timestamps, **not** status values.

**Canonical `bookings.status`:**

```
PENDING_VERIFICATION   → created, phone not yet OTP-verified (not shown to admin)
PENDING                → verified & awaiting admin action  (admin label: "NEW")
CONFIRMED              → admin reviewed/confirmed the lead
ASSIGNED               → a worker is currently assigned (an accepted job_assignment exists)
ON_THE_WAY
ARRIVED
IN_PROGRESS
COMPLETED
CANCELLED
DISPUTED
```

**Admin-only fields on `bookings` (not status values):**
`viewed_at TIMESTAMPTZ NULL`, `is_spam BOOLEAN DEFAULT FALSE`,
`closed_at TIMESTAMPTZ NULL`, `phone_verified BOOLEAN DEFAULT FALSE`.

**Lead-machine → status mapping:** `NEW = PENDING`, `VIEWED = PENDING + viewed_at`,
`SPAM = is_spam`, `CLOSED = COMPLETED + closed_at`.

**Superseded:** the three divergent state machines in `user_flow.md` (F-01 booking,
F-03 job, F-04 lead) and the `bookings` enum in `data_models.md`.

---

## D-02 — The Job Offer Lifecycle Lives in `job_assignments` (NEW MODEL)

The 30-second accept/decline/expire/reassign mechanic is **not** part of
`bookings.status`. It is an append-only offer ledger. The booking holds the *current*
worker; `job_assignments` holds *every* offer made.

See `data_models.md → job_assignments`. Status enum:
`OFFERED → ACCEPTED | DECLINED | EXPIRED`. On `ACCEPTED`, the booking moves to
`ASSIGNED` and the assignment's `worker_id` becomes `bookings.worker_id`.
On `DECLINED`/`EXPIRED`, the booking stays `CONFIRMED` and admin re-offers
(new `job_assignments` row, `attempt_no += 1`).

**Superseded:** the implicit assumption in `data_models.md` that `bookings.worker_id` +
`bookings.status` can represent the offer lifecycle. They cannot.

---

## D-03 — OTP: One Spec

| Parameter | Canonical value |
|---|---|
| Length | 6 digits, numeric, `secrets.randbelow` |
| Live store | **Redis** (atomic `incr`, TTL lockout) — authoritative for verification |
| Audit store | `otp_logs` table — phone, purpose, outcome, timestamps **only**; never enough to verify |
| Hashing | **bcrypt, cost 12** (the audit/Redis value is a bcrypt hash; SHA-256 is not used) |
| Validity | 10 minutes, single-use (deleted on success) |
| Max verify attempts | **3** per OTP → on 3rd failure, OTP invalidated |
| Resend cooldown | 60 seconds |
| Resend cap | **5 per phone per rolling hour** |
| Post-failure lockout | After invalidation, the phone must request a **new** OTP; a fresh send is allowed after the 60s cooldown (no separate multi-minute lockout) |
| Delivery | MSG91 → Fast2SMS → (intl) Twilio; see `integrations.md INT-002` |

**Mobile bot protection:** reCAPTCHA v3 is web-only. The Flutter apps protect
`otp/send` with **Play Integrity (Android) / App Attest (iOS)** + the per-phone
Redis throttle above. reCAPTCHA is **not** required on the OTP endpoint for app clients.

**Superseded:** the conflicting OTP specs in `base.md §6`, `non_functional.md §2.2`
(60s lockout), `integrations.md INT-002` (SHA-256, 30-min lockout, table-as-truth),
and `user_stories.md US-C006` / `features.md F-003` (10-min lockout).
The single-source-of-truth store is **Redis**; the table is audit-only.

---

## D-04 — Auth: Server-Authoritative Returning-User Fast Path

**A booking is created only after the phone is OTP-verified for this session.**
The flow is: submit form → OTP (if needed) → on verify, create booking as `PENDING`
and notify admin. A booking may exist transiently as `PENDING_VERIFICATION` for
idempotency/retry, but **admin is not notified and no worker is assignable** until
`phone_verified = TRUE`.

"Returning user skips OTP" is gated by a **valid server-issued refresh token** proving
this device previously verified this phone — **never** a `localStorage` phone string.
The server decides new-vs-returning; the client claim is untrusted.

| Token | Lifetime | Storage |
|---|---|---|
| Access (JWT, RS256) | 15 min | Web: memory only. Mobile: Keychain/Keystore |
| Refresh (JWT, RS256) | 30 days, rotated on use, blocklist on logout | Web: HttpOnly+Secure cookie. Mobile: secure enclave |

**Superseded:** `user_stories.md US-C007` and `user_flow.md F-01/F-05`
(localStorage `vsh_users` skip-OTP), and the "POST booking then OTP" ordering in
F-01. The live demo's `vsh_users`/`vsh_booking` client storage is **prototype-only**
and must not ship as the trust boundary.

---

## D-05 — User Roles on One Identity

One phone = one `users` row. A human may be both a customer and a worker. The JWT
carries a `roles` claim (`["customer"]`, `["worker"]`, or both). Worker endpoints
require the `worker` role **and** `workers.status = ACTIVE`; customer endpoints
require the `customer` role. The FCM `app_type` (customer/worker) routes pushes.

**Superseded:** the unstated role model in `data_models.md`.

---

## D-06 — API Contract: Frozen Conventions

- **Base + version:** all client/admin endpoints are under **`/api/v1/`**. No bare
  `/api/...` form. (Internal Next.js route handlers may proxy under `/api/` but call
  the Django API at `/api/v1/`.)
- **Auth refresh endpoint (canonical):** `POST /api/v1/auth/token/refresh/`.
- **Envelope:** every response uses the `{success, data, meta, error}` envelope from
  `base.md §5`. Errors carry a stable `error.code` from the Error Code Registry
  (to be authored; see Open Docs).
- **Idempotency:** mutating booking/assignment endpoints accept an `Idempotency-Key`
  header, persisted to `bookings.idempotency_key`.

**Superseded:** the `/api/...` (no v1) paths in `integrations.md` and
`non_functional.md`, and the `/auth/refresh/` variant.

---

## D-07 — Worker Schema: One Column, One Vocabulary

The worker lifecycle column is **`workers.status`** with values
`UNVERIFIED | PENDING_VERIFICATION | ACTIVE | REJECTED | SUSPENDED`
(plus `PARTIAL_REVIEW`, see D-13). The value for an approved worker is **`ACTIVE`**.

**Superseded:** `non_functional.md` SQL using `approval_status = 'APPROVED'`.
All indexes/queries use `status = 'ACTIVE'`.

---

## D-08 — Money Model Is Recorded From Day One (gateway deferred, amounts are not)

Even though the payment **gateway** is Phase 3, all **amounts** are persisted from
launch, or earnings/reports are fiction.

- `bookings.quoted_amount` and `final_amount` (price **snapshotted** at booking time so
  later catalog edits never rewrite history), `currency` (default `INR`).
- `job_earnings` / `payouts` table: gross, `commission_rate`, `commission_amount`,
  `net_payable`, `payout_status (PENDING|PROCESSING|PAID)`.
- `platform_config` holds the default `commission_rate` (overridable per category).

**Superseded:** the absence of any price/earnings field in `data_models.md`, while
`worker_app.md` / `features.md F-015` display earnings and payment status.

---

## D-09 — URLs & SEO: Slugs, Not Numeric IDs

- `services` gains a unique **`slug`**. Canonical service URL: `/services/[cat]/[slug]`.
  Legacy numeric `/services/[cat]/[id]` issues a **301** to the slug URL.
- Local-SEO city landing pages `/[city]/[cat]` are **in scope**: add a `cities` table
  and `getServicedCities()`. If a city has no active workers/services it is excluded
  from the sitemap (no thin/empty pages).
- Canonical, sitemap, JSON-LD, and OG all use the slug URL on `vsolvehub.com`.

**Superseded:** the numeric-`id` routing in `web_app.md` / live code vs. the
slug-based SEO in `non_functional.md §4`, and the missing `cities` model.

---

## D-10 — Real-Time Strategy

- **Admin assignment screen** uses **WebSocket (Django Channels)** — it must reflect a
  worker's accept/decline within the 30-second window; 60-second polling is too slow.
- **Customer track screen** uses 30-second polling at launch (WebSocket optional later).
- **Stack additions (mandatory):** Celery + Celery-beat (async notifications, timers,
  sweepers, exports) and Django Channels + Redis channel layer. These are load-bearing
  and must appear in `base.md`'s stack and repo structure.

**Superseded:** `base.md` omitting Celery/Channels; the "polling vs WebSocket"
ambivalence in `features.md F-005/F-007` and `admin_panel.md`.

---

## D-11 — The 30-Second Timer Is Server-Authoritative

When admin assigns, the server writes `job_assignments(status=OFFERED,
expires_at=now()+30s)` and schedules a Celery task at `expires_at`. If no `ACCEPTED`
by then, the server flips the row to `EXPIRED` and re-queues to admin. The client
countdown is **cosmetic**; the client `/timeout` call is an optimization, not the
source of truth. Handles offline workers and clock skew.

**Single-active-job invariant:** a worker may hold at most one assignment in
`OFFERED` or an `ASSIGNED` booking at a time. Enforced by a partial unique index +
`SELECT … FOR UPDATE` on assign, so two admins cannot double-assign.

**Superseded:** the client-driven `/timeout` in `integrations.md INT-003 §4c` as the
authority, and the unenforced "max 1 active job" note in `worker_app.md`.

---

## D-12 — Enquiry vs. Dispatch Categories

The marketplace has **two** fulfilment shapes:

| Shape | Categories | Path |
|---|---|---|
| **Dispatch** (worker assigned) | Construction, Technician, Beautician, Manpower, Vehicle | booking → assignment → status flow |
| **Enquiry** (admin confirms manually, often no worker) | Equipment Rental, Events, Accommodation (PG/rooms viewing & referral) | booking_type carries `enquiry_details JSONB`; no 30s timer; admin confirms |

Enquiry-only fields (event type, duration, quantity, venue, guest count, viewing date)
live in `bookings.enquiry_details JSONB`, validated per `booking_type`.

**Superseded:** the single dispatch-only model in `data_models.md` that forced
`service_id` + worker assignment onto rental/accommodation enquiries.

---

## D-13 — Re-Verification State

Editing identity-significant fields (skills that change category, service area to an
unsupported city) moves the worker to **`PARTIAL_REVIEW`** (added to D-07's enum):
they keep their `ACTIVE` history but cannot receive new jobs until an admin re-confirms.
Aadhaar/phone changes require support intervention (full re-KYC).

**Superseded:** `user_stories.md US-W014`'s "may trigger partial re-review" with no
state, and the missing `PARTIAL_REVIEW` value.

---

## D-14 — KYC / Aadhaar Depth

Worker onboarding captures the **Aadhaar number** (text) in addition to front/back
photos. The number is stored **AES-256-GCM encrypted** with `aadhaar_last4` for display
(`XXXX XXXX 4321`); raw number never appears in logs, API responses, or analytics.
Document **images** stay in a private S3 bucket (pre-signed, 15-min URLs).
`worker_documents` (images) and `worker_kyc` (encrypted number + bank, see D-08) are
distinct tables.

**Superseded:** the contradiction between `worker_app.md §4a` (photo-only) and
`non_functional.md §7.5` (stores an encrypted number + last4), and the divergent
`worker_documents` vs. `WorkerDocument` shapes.

---

## D-15 — Contact-Sharing & Privacy Policy

- Customer sees the worker's **name + skill + rating** on assignment, **not** a raw
  phone number. In-app/WhatsApp contact is via a **masked proxy number** (or in-app
  chat). The `worker_assigned` WhatsApp template therefore links to a proxy/chat,
  not `worker_phone`.
- Worker sees the **full customer address only after acceptance**; before acceptance,
  only the area is shown.

**Superseded:** `integrations.md WA-T02` exposing `worker_phone` directly, which
contradicts the "name + skill only" rule in `user_stories.md US-C009` /
`worker_app.md` critical UX rules.

---

## D-16 — Cancellation, Dispute & Notification-Receipt Models

- **Cancellations:** `cancellations` table (booking_id, cancelled_by, reason, penalty,
  refund_txn). Penalty policy keyed by the status at cancel time.
- **Disputes:** `disputes` table (booking_id, raised_by, issue_type, notes, resolution,
  resolved_by) backs the `DISPUTED` status + "raise an issue" types.
- **Notification receipts:** the notification log carries `provider`,
  `external_message_id`, and `delivered_at` so WhatsApp/email delivery webhooks can
  update it. There is **one** model — see D-17.

---

## D-17 — One Notification Model + One FCM Device Model

- Notifications use a **single** model (merge `notification_logs` and the
  `MessageLog`/`FCMDevice` shapes from `integrations.md`):
  `notification_logs(id, recipient_type, recipient_id, channel, provider, template_id,
  payload JSONB, status, external_message_id, error_message, sent_at, delivered_at,
  created_at)`.
- Device tokens use **one** `fcm_devices` table (added to the data model):
  `(id, user_id FK→users, fcm_token UNIQUE, platform, app_type, is_active, created_at,
  updated_at)`. Registration endpoint (canonical):
  `POST /api/v1/devices/fcm/register/ { fcm_token, platform, app_type }`.

**Superseded:** the two notification model names and two FCM endpoint/field shapes
across `data_models.md`, `features.md F-017`, and `integrations.md INT-003`.

---

## D-18 — Skill ↔ Service Taxonomy

A canonical **`skills`** table links worker capability to bookable services so admin's
"auto-filter workers by skill match" is a real join, not free-text matching.
`skills` ⇄ `service_sub_categories` (a skill maps to the sub-categories it can fulfil),
and `worker_skills.skill_id` → `skills.id` (replacing free-text `skill_name`).

**Superseded:** free-text `worker_skills.skill_name` with no link to services in
`data_models.md`.

---

## D-19 — Misc. Frozen Values

| Topic | Decision | Supersedes |
|---|---|---|
| Booking max advance date | **90 days** | `features.md F-002` (30 days) |
| Home page ISR revalidate | **1800s (30 min)** | `base.md §7` (3600) vs `non_functional.md §1.2` (1800) |
| Catalog size (canonical) | **849 services / 51 sub-categories / 8 categories** | "850"/"850+"/94 drift in README & home |
| Booking time | capture **time slot** (`MORNING/AFTERNOON/EVENING`) + optional exact time; "urgent < 2h" only when exact time given | slot vs `TimeField` split |
| SMS auto-read (Android) | use a **separate DLT-approved OTP template variant** containing the 11-char SMS-Retriever app hash | not previously addressed |
| Catalog source of truth | Postgres `services` (seeded from `lib/data.ts` once); frontend stops reading `data.ts` after cutover | migration path unspecified |

---

## Open Docs (still to author for full prod-readiness)

These were listed as "Upcoming" in `updates/changelog.md` and remain required:

1. **API contract spec** — endpoint-by-endpoint request/response/error, using D-06.
2. **Error code registry** — stable `error.code` catalog for the envelope.
3. **Test scenarios & QA checklist** — incl. the edge cases in this register.
4. **Go-live & security checklist** — pen-test scope, DLT/SPF/DKIM/DMARC, secrets,
   backups, rollback.
5. **Catalog seed/migration plan** — `lib/data.ts` → `services`/`skills`/`cities`.

---

*Maintainer: Product & Engineering. This register is updated whenever a cross-cutting
decision is made or a new contradiction is found. Bump the PRD version in `changelog.md`.*
