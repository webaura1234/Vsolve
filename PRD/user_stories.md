# VSolveHub — User Stories

> **Version:** 1.0 | **Last Updated:** June 2026  
> Format: Story ID · Priority · Story · Acceptance Criteria · Edge Cases

---

## Story Priority Legend
| Priority | Meaning |
|----------|---------|
| **P0** | Must have — blocking go-live |
| **P1** | Should have — ship in first release cycle |
| **P2** | Nice to have — post-launch enhancement |

---

## Section 1: Customer Stories

### US-C001 — Browse Service Categories
**Priority:** P0  
**As a** customer, **I want to** see all available service categories on the home page **so that** I can quickly find the type of service I need.

**Acceptance Criteria:**
- All 8 service categories are displayed in a visual grid (icon + name + tagline)
- Each category card is tappable and navigates to the category listing page
- Category count (number of services) is shown on each card
- Page loads within 2.5 seconds on 4G
- Grid is responsive: 2 columns on mobile, 4 on desktop

**Edge Cases:**
- If a category has 0 active services, it should be hidden from the grid
- Category images/icons must load with fallback placeholder if CDN fails

---

### US-C002 — Browse Services Within a Category
**Priority:** P0  
**As a** customer, **I want to** see all sub-categories and services within a category **so that** I can find the specific service I need.

**Acceptance Criteria:**
- Category page shows sub-category filter pills at the top (scrollable horizontal list)
- Service cards show: name, sub-category label, price range, description snippet
- Tapping a sub-category pill filters the list instantly (no page reload)
- Tapping 'All' shows all services in the category
- Service cards link to the service detail page
- Empty state shown if no services match the selected filter

**Edge Cases:**
- Filter pills scroll smoothly even with 15+ sub-categories
- Back navigation from service detail returns to same scroll position on category page

---

### US-C003 — View Service Detail
**Priority:** P0  
**As a** customer, **I want to** view detailed information about a specific service **so that** I can make an informed decision before booking.

**Acceptance Criteria:**
- Service detail page shows: name, full description, price range, sub-category, category breadcrumb
- 'Book Now' / 'Enquire' CTA button prominently shown
- WhatsApp quick-connect button always visible
- Related services (same sub-category) shown at the bottom
- Breadcrumb navigation: Home > Category > Sub-category > Service Name

**Edge Cases:**
- If service is inactive, show 404 page with suggestion to browse category
- Handle direct URL access (SSR fallback) gracefully

---

### US-C004 — Search for a Service
**Priority:** P1  
**As a** customer, **I want to** search for a service by name or keyword **so that** I can find what I need without browsing category by category.

**Acceptance Criteria:**
- Search bar accessible from home page and services page
- Results update as the user types (debounce: 300ms)
- Search covers service name, sub-category, and tags
- Each result shows: service name, category, price range
- 'No results' state shows popular categories as suggestions
- Search query persists if user navigates back

**Edge Cases:**
- Handle Telugu/Hindi characters in search gracefully
- Search with single character should not trigger API call
- Handle special characters without breaking search

---

### US-C005 — Submit a Booking / Enquiry
**Priority:** P0  
**As a** customer, **I want to** submit a booking or enquiry for a specific service **so that** VSolveHub can arrange the service for me.

**Acceptance Criteria:**
- Booking form fields: Full Name (required), Phone (required, 10-digit), Service Type (pre-filled), Preferred Date (required, must be future date), Preferred Time Slot (optional), Location/Address (required), Additional Notes (optional)
- All required fields validated before submission
- Phone field formats automatically (10-digit validation)
- Date picker prevents selection of past dates
- Submit button shows loading spinner while submitting
- Success: redirect to OTP screen (new user) or booking confirm (returning user)
- Failure: show inline error with retry option; form data preserved

**Edge Cases:**
- If user submits and network drops, show error with 'Try again' — do not double-submit
- If date is within next 2 hours, show note: 'For urgent requests, call/WhatsApp us directly'
- Form must be accessible via keyboard navigation only

---

### US-C006 — Verify Phone with OTP (New User)
**Priority:** P0  
**As a** new customer, **I want to** verify my phone number with an OTP **so that** my booking is confirmed and my account is created.

**Acceptance Criteria:**
- OTP sent within 30 seconds of form submission
- OTP input: 6 boxes for each digit, auto-advance on each input, auto-submit on 6th digit
- Incorrect OTP shows: 'Wrong OTP. X attempts remaining.'
- After 3 wrong attempts: OTP invalidated; input cleared, prompt to request a new OTP (60s cooldown — see `conventions.md` D-03)
- Resend OTP button: disabled with 60-second countdown; enabled after 60s
- Correct OTP: user account created, booking confirmed, navigate to /booking/confirm
- OTP expires after 10 minutes; expired OTP shows re-send prompt

**Edge Cases:**
- OTP SMS not received (bad number): show 'Didn't receive? Check number and try again'
- User closes tab and reopens: OTP screen restored from sessionStorage
- Handle OTP auto-read from SMS (Android SMS Retriever API in native app)

---

### US-C007 — Skip OTP as Returning User
**Priority:** P0  
**As a** returning customer, **I want to** skip the OTP step on repeat bookings **so that** I can book faster.

**Acceptance Criteria:**
- If the device holds a **valid server-issued refresh token** for this phone, the OTP screen is skipped. (The `localStorage` `vsh_users` check is **prototype-only** and must NOT be the trust boundary — see `conventions.md` D-04.)
- Booking is confirmed directly after form submission
- No data is pre-filled in the booking form beyond what returning user provides

**Edge Cases:**
- If returning user uses a different device (no localStorage), treated as new user
- If returning user clears browser data, treated as new user
- localStorage is not shared between normal and incognito modes

---

### US-C008 — View Booking Confirmation
**Priority:** P0  
**As a** customer, **I want to** see a booking confirmation with a reference number **so that** I have proof of my booking.

**Acceptance Criteria:**
- Confirmation screen shows: Booking Reference (VSH-XXXX), Service name, Scheduled date, Status: Pending
- 'Track your booking' button navigates to tracking page
- 'Book another service' CTA shown
- WhatsApp confirmation received within 60 seconds
- Confirmation screen is shareable (native share API where available)

**Edge Cases:**
- If confirmation screen is refreshed, it should re-fetch booking data (not re-submit)
- Booking ref is displayed in large, copyable text

---

### US-C009 — Track Booking Status
**Priority:** P0  
**As a** customer, **I want to** track the real-time status of my booking **so that** I always know what's happening with my service request.

**Acceptance Criteria:**
- Status timeline shows all stages: Pending → Confirmed → Assigned → On the Way → In Progress → Completed
- Current status highlighted; past statuses shown as completed
- Each status shows timestamp when it was set
- If worker is assigned: worker name, skill shown (not full personal details)
- WhatsApp button always visible for direct contact
- Page can be bookmarked and shared via URL (booking ref in query params)

**Edge Cases:**
- If booking is cancelled: show cancellation reason and timestamp
- If status hasn't changed in 2 hours: show 'Need help?' support contact
- Handle offline state: show cached last-known status with 'Reconnecting...' indicator

---

### US-C010 — Save a Service to Wishlist
**Priority:** P1  
**As a** customer, **I want to** save services I'm interested in **so that** I can easily find and book them later.

**Acceptance Criteria:**
- Heart/bookmark icon on every service card and detail page
- Tapping saves to profile's 'Saved Services' list
- Tapping again removes from saved
- Saved count visible on profile nav item
- Saved services accessible at /profile/saved
- Saved list persists across sessions (localStorage + server sync post-login)

**Edge Cases:**
- If service is later deactivated: show in saved list with 'Currently unavailable' tag
- Saved services are preserved if user logs out and back in

---

### US-C011 — View Booking History
**Priority:** P1  
**As a** customer, **I want to** view all my past and current bookings **so that** I can track my service history and re-book if needed.

**Acceptance Criteria:**
- Bookings listed in reverse chronological order (most recent first)
- Each booking card shows: service name, date, status badge, booking ref
- Tapping a booking shows full booking details + status timeline
- Status badges are color-coded: Pending (amber), Confirmed (blue), Completed (green), Cancelled (red)
- Empty state: 'No bookings yet. Book your first service!' with CTA

**Edge Cases:**
- Very long booking history (50+ items): paginate or lazy-load
- Mix of active and historical bookings shown in same list

---

### US-C012 — Rate a Completed Service
**Priority:** P1  
**As a** customer, **I want to** rate the worker and service after a job is completed **so that** I can help other customers and give feedback.

**Acceptance Criteria:**
- Rating prompt appears after booking status moves to COMPLETED
- Rating: 1–5 stars (required); comment: optional text up to 300 characters
- Rating can only be submitted once per booking
- After rating: 'Thank you for your feedback!' confirmation
- Rating visible on worker's profile (avg score)

**Edge Cases:**
- Customer can skip rating (X button or 'Not now')
- Rating prompt shown max once; not shown again after skip or submit

---

### US-C013 — Contact via WhatsApp
**Priority:** P0  
**As a** customer, **I want to** contact VSolveHub via WhatsApp on any page **so that** I can get quick help without calling.

**Acceptance Criteria:**
- WhatsApp floating action button (FAB) visible on all pages (bottom-right)
- FAB opens WhatsApp with pre-filled message: 'Hi, I need help with [current page context]'
- WhatsApp number: as configured in environment
- On mobile: opens WhatsApp app directly
- On desktop: opens WhatsApp Web

**Edge Cases:**
- If WhatsApp not installed on mobile: fall back to `https://wa.me/` URL which handles it
- FAB should not cover booking form CTAs on small screens

---

### US-C014 — Equipment Rental Enquiry
**Priority:** P0  
**As a** customer, **I want to** submit an enquiry for equipment rental **so that** VSolveHub can confirm availability and pricing for my event.

**Acceptance Criteria:**
- Rental enquiry form has additional fields: Event type, Duration, Quantity required
- Form clearly states: 'Our team will confirm availability and pricing within 2 hours'
- Enquiry reference generated (VSH-R-XXXX)
- WhatsApp confirmation sent to customer

**Edge Cases:**
- Customer submits rental enquiry for a past date — show validation error
- Customer submits without knowing exact quantity — 'Quantity (approximate)' field is optional

---

### US-C015 — View FAQ
**Priority:** P1  
**As a** customer, **I want to** search and browse frequently asked questions **so that** I can get answers without contacting support.

**Acceptance Criteria:**
- FAQ searchable by keyword
- Questions grouped by topic (Booking, Payment, Worker, Cancellation, etc.)
- Accordion expand/collapse for each question
- WhatsApp CTA at bottom: 'Didn't find your answer?'

**Edge Cases:**
- No search results: show 'Try different keywords' + WhatsApp contact
- Search result highlights matched keyword in question text

---

### US-C016 — Contact Us
**Priority:** P1  
**As a** customer, **I want to** fill out a contact form or find contact details **so that** I can reach VSolveHub for any enquiry.

**Acceptance Criteria:**
- Contact form: Name, Phone, Email (optional), Message, reCAPTCHA
- Phone numbers, email, and WhatsApp links prominently displayed
- Google Maps embed showing office location
- Social media links (WhatsApp, Instagram, Facebook)
- Form submission sends email to admin + WhatsApp confirmation to customer

**Edge Cases:**
- Contact form submitted without being related to a booking — stored as 'General Enquiry' in admin
- Handle emoji in message text

---

### US-C017 — View Gallery
**Priority:** P1  
**As a** customer, **I want to** browse photos of completed work and events **so that** I can see the quality of work before booking.

**Acceptance Criteria:**
- Gallery shows a masonry grid of photos
- Category filter pills: All, Construction, Events, Beautician, etc.
- Lightbox on tap: full-screen image view with swipe navigation
- Images lazy-loaded for performance

**Edge Cases:**
- No images for a selected category: show 'Photos coming soon'
- Handle slow image loading with skeleton placeholders

---

### US-C018 — Manage Profile
**Priority:** P1  
**As a** customer, **I want to** view and edit my profile details **so that** my information is up to date.

**Acceptance Criteria:**
- View and edit: Name, Email, Profile photo
- Phone number: displayed as read-only (primary identifier, not editable)
- Address book: add, edit, set default, delete saved addresses
- Saved payment methods: add/remove (UI only in Phase 1)
- Changes saved to localStorage and synced to server when backend is live

**Edge Cases:**
- Profile photo upload: must validate file type and size before upload
- If name is cleared: show validation error (name is required)

---

### US-C019 — Use Wallet Balance
**Priority:** P2  
**As a** customer, **I want to** see my wallet balance and transaction history **so that** I can use credits from referrals.

**Acceptance Criteria:**
- Wallet balance shown prominently on wallet page
- Transaction list: credit/debit, amount, label, date
- Referral code displayed with share button
- Using wallet: apply wallet balance at checkout (Phase 3 with payment gateway)

**Edge Cases:**
- Wallet balance of 0: show empty state with referral CTA
- Failed wallet debit: show error; do not deduct balance

---

### US-C020 — Refer a Friend
**Priority:** P2  
**As a** customer, **I want to** share my referral code with friends **so that** we both earn wallet credits.

**Acceptance Criteria:**
- Unique referral code generated per user (based on name)
- Share via native share API or copy to clipboard
- Wallet credited when referred user completes first booking
- Referral count visible on wallet screen

**Edge Cases:**
- Self-referral: detect and reject
- Referral code shared but user never books: no credit given

---

## Section 2: Worker Stories

### US-W001 — Download and Register on Worker App
**Priority:** P0  
**As a** worker, **I want to** register on the Worker App with my phone number **so that** I can start the onboarding process.

**Acceptance Criteria:**
- App available on Google Play Store (Android) and App Store (iOS)
- Splash screen with 'Join as a Worker' CTA
- Phone number input: 10-digit Indian mobile, validated in real-time
- OTP sent within 30 seconds of number entry
- OTP entry: 6-digit input with auto-advance and auto-submit
- After OTP: account created with status UNVERIFIED
- Welcome screen shown before profile setup

**Edge Cases:**
- Number already registered: show 'This number is already registered. Login instead.'
- OTP not received: resend after 60-second cooldown

---

### US-W002 — Set Up Profile
**Priority:** P0  
**As a** worker, **I want to** fill in my personal and professional details **so that** my profile is ready for verification.

**Acceptance Criteria:**
- Fields: Full Name, Date of Birth, Gender (Male/Female/Other), Profile Photo (live selfie)
- Name: 3–50 characters, letters and spaces only
- DOB: must be 18+ years old
- Selfie: taken live using in-app camera — cannot select from gallery
- Progress bar shown: 'Step 2 of 5 — Personal Details'
- Data auto-saved on each step; worker can resume if app is closed

**Edge Cases:**
- Worker younger than 18: block with 'You must be 18+ to register'
- Poor lighting for selfie: suggest better lighting before proceeding

---

### US-W003 — Select Skills
**Priority:** P0  
**As a** worker, **I want to** select my primary skill and sub-skills **so that** I receive relevant job notifications.

**Acceptance Criteria:**
- Primary skill: single select from category list (Electrician, Plumber, Mason, AC Technician, etc.)
- Sub-skills: multi-select from list for chosen primary skill
- Experience: dropdown (< 1 year, 1–3 years, 3–5 years, 5–10 years, 10+ years)
- Service area: city search + pincode + radius (5km / 10km / 20km)
- Language preferences: multi-select (Telugu, Hindi, English)

**Edge Cases:**
- Worker changes primary skill: sub-skills reset to match new primary skill
- If preferred sub-skill not in list: 'Other' option with text field

---

### US-W004 — Upload Documents
**Priority:** P0  
**As a** worker, **I want to** upload my Aadhaar card and other documents **so that** my identity can be verified.

**Acceptance Criteria:**
- Aadhaar front: JPEG/PNG, max 5MB, clear and readable
- Aadhaar back: JPEG/PNG, max 5MB
- Skill certificate: optional upload
- Bank account: account number + IFSC code + account holder name (OR UPI ID)
- Each upload shows: file name, size, upload progress bar, success/error state
- Preview of uploaded document with option to re-upload
- All fields encrypted in transit (HTTPS) and at rest (AES-256 for Aadhaar + bank)

**Edge Cases:**
- File too large (>5MB): show 'File too large. Please compress and try again.'
- Unsupported file type: show 'Please upload a JPEG or PNG image.'
- Slow upload (poor connectivity): show progress bar; allow retry on failure

---

### US-W005 — Submit Profile for Verification
**Priority:** P0  
**As a** worker, **I want to** review and submit my complete profile **so that** VSolveHub can verify and approve me.

**Acceptance Criteria:**
- Review screen shows all submitted info: photo, name, skills, area, documents uploaded
- Edit button on each section to go back and correct
- Submit button clearly labeled: 'Submit for Verification'
- On submit: status → PENDING_VERIFICATION
- WhatsApp message sent to worker: 'Your profile is under review. We'll notify you in 24–48 hours.'
- Locked waiting screen shown with estimated review time
- Worker cannot access job-receiving features until approved

**Edge Cases:**
- If worker leaves app and returns: show locked screen with submission confirmation
- If backend submission fails: show retry option; do not re-submit duplicate

---

### US-W006 — Receive Verification Approval Notification
**Priority:** P0  
**As a** worker, **I want to** be notified immediately when my profile is approved **so that** I can start receiving jobs.

**Acceptance Criteria:**
- Push notification received: '🎉 You're approved! Open the app to start receiving jobs.'
- WhatsApp message: 'Congratulations Raju! Your VSolveHub profile is approved. You can now go ONLINE and receive jobs.'
- App opens to Onboarding Tutorial (3 slides) on first post-approval launch
- After tutorial: HOME screen with ONLINE toggle visible

**Edge Cases:**
- Push notification tapped: deep links into the app (not just home screen)
- If notification not received: worker can check status manually in app

---

### US-W007 — Handle Rejection and Resubmit
**Priority:** P0  
**As a** worker, **I want to** understand why my profile was rejected and fix the issue **so that** I can resubmit and get approved.

**Acceptance Criteria:**
- Push + WhatsApp notification: 'Your profile was not approved. Reason: [specific reason]'
- App shows REJECTED status screen with rejection reason clearly displayed
- 'Fix and Resubmit' button takes worker to the specific step that needs correction
- Worker can re-upload documents or update details
- After fixing: resubmit → status → PENDING_VERIFICATION (marked as 'Resubmission' in admin)
- Worker can resubmit up to 3 times; after 3 rejections, must contact support

**Edge Cases:**
- Rejection reason vague ('Documents unclear'): worker can contact support via WhatsApp
- Admin rejects wrong worker by mistake: admin can un-reject and re-review

---

### US-W008 — Toggle ONLINE / OFFLINE
**Priority:** P0  
**As an** approved worker, **I want to** toggle my availability online/offline **so that** I only receive job notifications when I'm available to work.

**Acceptance Criteria:**
- ONLINE/OFFLINE toggle prominently on home screen
- Going ONLINE: prompts for location permission (required)
- If location denied: explain why location is needed; cannot go online without it
- ONLINE state: green indicator, 'Waiting for jobs' message
- OFFLINE state: grey indicator, 'You are offline. Toggle to receive jobs.'
- Status persists across app sessions (reopening app restores last state)
- If worker goes offline while on an active job: show warning 'You have an active job. Complete it before going offline.'

**Edge Cases:**
- Network drops while ONLINE: show 'Connection lost. Jobs may not reach you.' banner
- Worker's phone dies while ONLINE: auto-set to OFFLINE after 30-minute inactivity

---

### US-W009 — Receive Job Notification
**Priority:** P0  
**As an** online approved worker, **I want to** receive a real-time notification when a new job is assigned **so that** I can decide to accept or decline.

**Acceptance Criteria:**
- High-priority push notification wakes device (even if app is in background)
- In-app: full-screen job alert card with 30-second countdown timer
- Job card shows: Service type, Location area (not full address), Estimated earnings, Distance from worker
- Accept and Decline buttons clearly visible with timer
- Timer displayed as large countdown number + animated progress ring
- Sound alert on job notification (respects device sound settings)

**Edge Cases:**
- Worker receives notification but app is not installed: notification still delivered
- Multiple jobs dispatched at once: queue them; show one at a time
- Notification arrives when worker is on a call: don't interrupt call; show banner

---

### US-W010 — Accept a Job Within 30 Seconds
**Priority:** P0  
**As a** worker, **I want to** accept a job within 30 seconds **so that** the job is confirmed and the customer is notified.

**Acceptance Criteria:**
- Tap 'Accept': job accepted, status → ACCEPTED
- Customer WhatsApp: 'Your worker [name] has been assigned for VSH-XXXX'
- Worker sees active job screen: customer area, service type, scheduled time
- Full customer address revealed after acceptance (not before)
- Acceptance recorded with timestamp

**Edge Cases:**
- Worker taps accept at exactly 0 seconds: treat as accepted if API receives before timeout
- Network lag during acceptance: show 'Accepting...' spinner; confirm or show error

---

### US-W011 — Decline a Job
**Priority:** P0  
**As a** worker, **I want to** decline a job I cannot take **so that** it can be reassigned to another worker.

**Acceptance Criteria:**
- Tap 'Decline': reason selection modal appears
- Reasons: 'I'm busy', 'Too far from me', 'Can't do this service', 'Other'
- Selecting reason and confirming: job returns to admin queue
- Worker sees: 'Job declined. Stay ONLINE to receive more jobs.'
- Decline count tracked; excessive declines flagged in admin

**Edge Cases:**
- Worker declines 5 jobs in a row without completing one: admin notified; review triggered
- Worker declines then realizes mistake: cannot un-decline once submitted

---

### US-W012 — Update Job Status
**Priority:** P0  
**As a** worker, **I want to** update the status of my active job step by step **so that** the customer and admin are always informed.

**Acceptance Criteria:**
- Status buttons shown sequentially: On the Way → Arrived → Start Job → Mark Complete
- Each status tap requires confirmation: 'Confirm: Mark as [status]?' YES/NO
- Each status update: customer WhatsApp notification sent automatically
- On 'Mark Complete': worker sees rating prompt for customer (optional)
- Completed status triggers customer rating prompt in Customer App/Web

**Edge Cases:**
- Worker marks 'On the Way' but hasn't left: admin can see timestamp vs. expected arrival
- Worker loses internet: status updates queued and sent when connectivity restored

---

### US-W013 — View Earnings Dashboard
**Priority:** P1  
**As a** worker, **I want to** see my earnings and completed job history **so that** I know how much I've earned and can track my performance.

**Acceptance Criteria:**
- Today's earnings, weekly earnings, monthly earnings shown
- Total jobs completed (all-time, this month)
- Average rating displayed prominently
- List of completed jobs: service type, customer area, date, earnings
- Payment status per job: Pending / Paid

**Edge Cases:**
- New worker with no completed jobs: show encouraging empty state 'Complete your first job to see earnings!'
- Earnings data not yet synced: show last-known data with sync timestamp

---

### US-W014 — Manage Worker Profile
**Priority:** P1  
**As a** worker, **I want to** update my profile, skills, and availability **so that** my profile reflects my current capabilities.

**Acceptance Criteria:**
- Edit: profile photo, name, skills, service area, languages
- Cannot edit: phone number (primary identifier), Aadhaar details (requires re-verification)
- Changes saved immediately to server
- If skill changes significantly: admin notified; may trigger partial re-review

**Edge Cases:**
- Worker changes service area to a city where VSolveHub doesn't operate yet: show warning
- Editing profile during an active job: allow, but changes take effect after job completes

---

### US-W015 — View My Rating
**Priority:** P1  
**As a** worker, **I want to** see my average rating and individual reviews **so that** I can understand my performance.

**Acceptance Criteria:**
- Average rating shown with star visual
- Total number of ratings shown
- Individual reviews: service name, customer rating, comment (if provided), date
- Rating cannot be disputed through app (contact support for appeals)

**Edge Cases:**
- Less than 5 ratings: show 'Rating based on X reviews' disclaimer
- 0 ratings: show 'No ratings yet. Complete your first job to start building your reputation.'

---

### US-W016 — Set Availability Schedule
**Priority:** P2  
**As a** worker, **I want to** set my available days and hours **so that** I don't receive job notifications when I'm not working.

**Acceptance Criteria:**
- Day-by-day availability grid: Mon–Sun
- For each active day: set start time and end time
- Availability schedule saved to server
- Worker still needs to go ONLINE manually each day; schedule is for admin visibility

**Edge Cases:**
- Worker sets contradicting hours (end time before start time): validation error
- Worker with no schedule set: treated as available all times (default)

---

## Section 3: Admin Stories

### US-A001 — View Lead Dashboard
**Priority:** P0  
**As an** admin, **I want to** see all incoming leads and bookings in a real-time dashboard **so that** I can manage them efficiently.

**Acceptance Criteria:**
- Dashboard shows: Total leads today, Pending leads, Active jobs, Completed today
- Lead list: customer name, service type, area, date, status badge
- Default sort: most recent first
- Auto-refresh every 60 seconds (or WebSocket update)
- Status badges color-coded: NEW (orange), ASSIGNED (blue), IN_PROGRESS (purple), COMPLETED (green)

**Edge Cases:**
- 100+ leads in one day: paginate list (20 per page)
- Lead received at midnight: appears on next day's dashboard

---

### US-A002 — View and Filter Leads
**Priority:** P0  
**As an** admin, **I want to** filter leads by status, category, and date **so that** I can focus on what needs attention.

**Acceptance Criteria:**
- Filter by: Status (All, Pending, Assigned, In Progress, Completed, Cancelled)
- Filter by: Service Category (All + 8 categories)
- Filter by: Date range (Today, This Week, Custom)
- Filter by: Area / City
- Applied filters persist during session
- Filter count badge shown on filter button

**Edge Cases:**
- Combination of filters returns 0 results: show 'No leads matching these filters'
- Filters reset on dashboard refresh: keep filters in URL query params

---

### US-A003 — Assign Worker to a Lead
**Priority:** P0  
**As an** admin, **I want to** assign a verified, online worker to a customer's booking **so that** the job gets done.

**Acceptance Criteria:**
- Open lead → 'Assign Worker' button
- Worker list filtered by: matching skill + ONLINE status + service area match
- Worker card shows: name, photo, rating, distance from customer, current status
- Click 'Assign': 30-second job notification sent to worker's app
- Admin sees real-time: 'Waiting for worker response (X seconds)'
- On acceptance: lead status → ASSIGNED; customer auto-notified via WhatsApp
- On decline/timeout: admin reassigns from worker list

**Edge Cases:**
- No workers online for that skill: show 'No workers online. Try calling workers directly.'
- Admin assigns worker who goes OFFLINE before accepting: handle timeout and re-assign

---

### US-A004 — Approve Worker Profile
**Priority:** P0  
**As an** admin, **I want to** review and approve a worker's submitted profile **so that** they can start receiving jobs.

**Acceptance Criteria:**
- Verification queue: list of PENDING_VERIFICATION workers, newest first
- Worker profile view: photo, name, DOB, skills, area, documents (Aadhaar front/back, selfie, certificate)
- Document preview: tap to view full-size image
- 'Approve' button: sets worker status → ACTIVE, triggers push + WhatsApp notification to worker
- 'Reject' button: opens rejection reason form; reason sent to worker

**Edge Cases:**
- Aadhaar image too blurry to verify: reject with reason 'Aadhaar photo unclear. Please re-upload.'
- Worker resubmits: resubmission labeled 'Attempt 2' in admin queue
- Admin approves wrong profile accidentally: admin can suspend and re-review

---

### US-A005 — Reject Worker with Reason
**Priority:** P0  
**As an** admin, **I want to** reject a worker application with a specific reason **so that** the worker knows exactly what to fix.

**Acceptance Criteria:**
- Rejection form: required reason field (dropdown + optional custom text)
- Reason options: 'Aadhaar photo unclear', 'Selfie does not match Aadhaar', 'Invalid documents', 'Incomplete profile', 'Area not serviceable', 'Other (specify)'
- On submit: worker status → REJECTED; push + WhatsApp sent with reason
- Rejection reason visible to worker in app
- Admin notes field (internal, not shown to worker)

**Edge Cases:**
- Admin rejects without selecting reason: validation error
- Worker receives rejection but WhatsApp delivery fails: fallback to push notification only

---

### US-A006 — Manage Service Catalog
**Priority:** P1  
**As an** admin, **I want to** add, edit, and deactivate services in the catalog **so that** the platform always reflects available offerings.

**Acceptance Criteria:**
- CRUD for: Categories, Sub-categories, Services
- Add service: name, description, category, sub-category, price range, icon, display order
- Edit service: all fields editable
- Deactivate service: soft delete (service hidden from customer view; not deleted from DB)
- Changes take effect immediately (ISR revalidation triggered)

**Edge Cases:**
- Deactivating a service that has active bookings: show warning 'X active bookings exist for this service. Deactivating will not affect them.'
- Duplicate service name in same sub-category: warn admin but allow (different workers may offer same service)

---

### US-A007 — Send WhatsApp Message to Customer
**Priority:** P1  
**As an** admin, **I want to** send a WhatsApp message to a customer from within the dashboard **so that** I can communicate updates without switching apps.

**Acceptance Criteria:**
- In lead detail view: 'WhatsApp' button opens click-to-chat to customer's number
- Admin can also trigger pre-built template messages: 'Booking Confirmed', 'Worker On the Way', 'Job Completed'
- Message log visible in lead detail for audit trail

**Edge Cases:**
- Customer's WhatsApp not active on that number: delivery receipt shows 'undelivered'
- Template message variables not filled: validation before sending

---

### US-A008 — View Analytics Overview
**Priority:** P2  
**As an** admin, **I want to** see platform performance metrics **so that** I can understand growth and identify issues.

**Acceptance Criteria:**
- Metrics shown: Total bookings (daily/weekly/monthly), Revenue/GMV, Top service categories, Worker acceptance rate, Avg booking-to-completion time
- Date range selector
- Charts: line graph (bookings over time), pie chart (category distribution)

**Edge Cases:**
- Date range with no data: show empty chart with 'No data for this period'

---

### US-A009 — Export Leads as CSV
**Priority:** P2  
**As an** admin, **I want to** export lead data as CSV **so that** I can process and analyse data in spreadsheets.

**Acceptance Criteria:**
- 'Export CSV' button in leads list
- Export applies current filters (date range, status, category)
- CSV includes: Booking ref, Customer name, Phone, Service, Date, Status, Worker assigned, Created at
- File downloads immediately (for up to 1,000 records); email for larger sets

**Edge Cases:**
- CSV with 10,000+ records: queue export, send download link via email to admin

---

### US-A010 — Manage Content (Banners, Images)
**Priority:** P1  
**As an** admin, **I want to** update homepage banners and service images **so that** the website content stays current.

**Acceptance Criteria:**
- Upload new hero banner images (recommended dimensions shown)
- Set gallery images per service category
- Preview before saving
- Changes live within 5 minutes (cache revalidation)

**Edge Cases:**
- Wrong image dimensions: show warning but allow upload
- Image upload fails: retry option shown

---

### US-A011 — Suspend a Worker
**Priority:** P1  
**As an** admin, **I want to** suspend a worker who has received complaints **so that** platform quality is maintained.

**Acceptance Criteria:**
- 'Suspend' action on worker profile
- Required: suspension reason (internal)
- Suspended worker: status → SUSPENDED; cannot go ONLINE; push notification sent
- Admin can reinstate: status → ACTIVE
- Suspension log visible in admin for audit trail

**Edge Cases:**
- Suspended worker has an active job: admin must reassign the job first before suspension takes effect
