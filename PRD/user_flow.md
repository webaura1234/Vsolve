# VSolveHub — User Flows & Diagrams

> **Version:** 1.0 | **Last Updated:** June 2026  
> All flows cover: happy path · error path · empty state · edge cases

---

## Flow Index

| # | Flow | Users | Trigger |
|---|------|-------|---------|
| [F-01](#f-01-customer-booking-flow) | Customer Booking Flow | Customer | Wants to book a service |
| [F-02](#f-02-worker-onboarding--verification-flow) | Worker Onboarding & Verification (Rapido-Style) | Worker | Downloads Worker App |
| [F-03](#f-03-worker-job-acceptance-flow) | Worker Job Acceptance Flow | Worker + Admin | Admin assigns a job |
| [F-04](#f-04-admin-lead-management-flow) | Admin Lead Management Flow | Admin | New booking comes in |
| [F-05](#f-05-new-customer-onboarding-web) | New Customer Onboarding (Web) | Customer | First visit to website |
| [F-06](#f-06-equipment-rental-enquiry-flow) | Equipment Rental Enquiry Flow | Customer + Admin | Customer wants to rent equipment |
| [F-07](#f-07-worker-web-registration-flow) | Worker Web Registration (Job Seeker) | Worker | Visits website to register |

---

## F-01: Customer Booking Flow

### Overview
End-to-end from landing on the platform to booking confirmed and tracked. Covers new users (OTP required) and returning users (OTP skipped).

> ⚠️ **Superseded by `conventions.md` D-04/D-05 (security).** Two things in the diagram
> below are prototype-only and must NOT ship as drawn:
> 1. The booking is shown being created *before* OTP. In production the row is created
>    as `PENDING_VERIFICATION`, and is only promoted to `PENDING` / shown to admin
>    *after* OTP success (prevents unverified/bot leads paging the admin).
> 2. "Returning user (phone in `localStorage`)" must be gated by a **valid server-issued
>    refresh token**, never a client `localStorage` string — otherwise anyone can book
>    on behalf of any phone with zero verification.

### Flow Diagram

```mermaid
flowchart TD
    A([Customer opens VSolveHub]) --> B[Browse Home Page\nCategory grid, popular picks]
    B --> C{How does customer navigate?}
    C -->|Taps category chip| D[Category Listing Page\n/services/cat]
    C -->|Uses search bar| E[Search Results\nFiltered service list]
    C -->|Taps popular pick| F[Service Detail Page\n/services/cat/id]
    D --> G[Select Sub-category\nFilter pills]
    G --> F
    E --> F
    F --> H[Read service description\nView price range and details]
    H --> I{Action}
    I -->|WhatsApp icon| J[Open WhatsApp chat\nwith VSolveHub]
    I -->|Book Now / Enquire| K[Booking Form Modal/Page]
    K --> L[Fill form:\nName, Phone, Service, Date, Location, Notes]
    L --> M[reCAPTCHA v3 verify]
    M --> N{Validation}
    N -->|Invalid fields| O[Show field errors inline\nKeep form open]
    O --> L
    N -->|Valid| P[Submit booking\nPOST /api/v1/bookings/]
    P --> Q{Is returning user?\nPhone in localStorage}
    Q -->|Yes: phone known| R[Skip OTP\nGo directly to confirm]
    Q -->|No: new user| S[Send OTP via SMS\nMSG91 / Fast2SMS]
    S --> T[OTP Verification Screen\n/booking/otp]
    T --> U[Customer enters 6-digit OTP]
    U --> V{OTP correct?}
    V -->|Wrong OTP| W{Attempts remaining?}
    W -->|< 3 attempts| X[Show error\nX attempts remaining]
    X --> U
    W -->|3 attempts used| Y[Lock out 10 minutes\nShow timer]
    Y --> Z[Customer waits or contacts support]
    V -->|Correct| AA[OTP verified\nCreate/link user account]
    AA --> R
    R --> AB[Booking Confirmed Screen\n/booking/confirm]
    AB --> AC[Generate booking ref: VSH-XXXX]
    AC --> AD[WhatsApp message sent to customer\n'Booking VSH-XXXX confirmed']
    AD --> AE[Admin notified\nNew lead in dashboard]
    AB --> AF[Track Booking button]
    AF --> AG[Booking Status Page\n/booking/track]
    AG --> AH{Current Status}
    AH -->|Pending| AI[⏳ Pending\nAdmin reviewing your request]
    AH -->|Confirmed| AJ[✅ Confirmed\nWorker being assigned]
    AH -->|Assigned| AK[👷 Worker assigned\nWorker name + ETA shown]
    AH -->|On the Way| AL[🚗 Worker on the way\nWhatsApp update sent]
    AH -->|In Progress| AM[🔧 Job in progress]
    AH -->|Completed| AN[✅ Completed!\nRate your experience]
    AN --> AO[Rating Screen\n1-5 stars + optional comment]
```

### OTP Resend Flow
```mermaid
flowchart LR
    A[OTP Screen shown] --> B{Resend timer\n60 seconds}
    B -->|Timer running| C[Resend button DISABLED\nShow countdown]
    B -->|Timer expired| D[Resend button ENABLED]
    D --> E[Tap Resend OTP]
    E --> F[New OTP sent\nAttempt counter reset]
    F --> B
```

### System Sequence: Booking Submission
```mermaid
sequenceDiagram
    participant C as Customer Browser
    participant N as Next.js API Route
    participant D as Django REST API
    participant DB as PostgreSQL
    participant W as WhatsApp API (WATI)
    participant A as Admin Dashboard

    C->>N: POST /api/bookings (form data + reCAPTCHA token)
    N->>D: POST /api/v1/bookings/ (forward with auth)
    D->>D: Validate reCAPTCHA token (Google API)
    D->>D: Validate input fields
    D->>DB: INSERT booking (status=PENDING)
    DB-->>D: booking_id, booking_ref=VSH-0042
    D->>W: Send WhatsApp template 'booking_confirmed' to customer
    D->>A: Emit new lead event (WebSocket or polling)
    D-->>N: 201 { success, data: { booking_ref, status } }
    N-->>C: Redirect to /booking/confirm?ref=VSH-0042
```

### Booking Status State Machine
```mermaid
stateDiagram-v2
    [*] --> PENDING: Booking submitted
    PENDING --> CONFIRMED: Admin reviews lead
    CONFIRMED --> ASSIGNED: Worker assigned by admin
    ASSIGNED --> ON_THE_WAY: Worker taps 'On the Way'
    ON_THE_WAY --> ARRIVED: Worker taps 'Arrived'
    ARRIVED --> IN_PROGRESS: Worker taps 'Start Job'
    IN_PROGRESS --> COMPLETED: Worker taps 'Mark Complete'
    PENDING --> CANCELLED: Customer or admin cancels
    CONFIRMED --> CANCELLED: Customer cancels (before assignment)
    ASSIGNED --> CANCELLED: Customer cancels (with penalty policy)
    COMPLETED --> [*]
    CANCELLED --> [*]
```

### Edge Cases
| Scenario | Handling |
|----------|----------|
| Network error during booking submit | Show retry button; form data preserved |
| WhatsApp API down | Continue booking; fallback to SMS + email |
| OTP SMS not delivered | Customer can resend after 60s; contact support link shown |
| Returning user but different phone number | Treat as new user; fresh OTP |
| Customer books same service twice | Allow; creates two separate bookings |

---

## F-02: Worker Onboarding & Verification Flow

> **Inspired by:** Rapido Captain onboarding, Uber Eats delivery partner verification  
> **Core principle:** NO worker can receive or accept any job until they are fully verified and approved by admin.
>
> **v1.1 Update:** Aadhaar verification is now done via DigiLocker (government OAuth) in Stage 3 as the primary path. Manual Aadhaar photo upload is the fallback. This eliminates document quality rejection reasons and reduces admin review time for most workers.

### Overview of 7 Stages

```mermaid
flowchart TD
    subgraph STAGE1["Stage 1 — Registration"]
        A([Worker downloads Worker App]) --> B[Splash screen\n'Join as a Worker']
        B --> C[Enter mobile number\n10-digit Indian number]
        C --> D[OTP sent via SMS\nMSG91 / Fast2SMS]
        D --> E[Enter 6-digit OTP]
        E --> F{OTP Valid?}
        F -->|No - retry| E
        F -->|3 fails - lockout| G[10-min lockout\nContact support]
        F -->|Yes| H[Account created\nStatus: UNVERIFIED]
    end

    subgraph STAGE2["Stage 2 — Profile Setup"]
        H --> I[Personal Details\nName, Date of Birth, Gender]
        I --> J[Profile Photo\nSelfie taken live in-app\nNOT from gallery]
        J --> K[Primary Skill Selection\nElectrician / Plumber / Mason / etc.]
        K --> L[Sub-skills Selection\nMulti-select from skill list]
        L --> M[Experience\nYears in this trade]
        M --> N[Service Area\nCity + Pincode radius: 5km / 10km / 20km]
        N --> O[Language Preferences\nTelugu / Hindi / English]
    end

    subgraph STAGE3["Stage 3 — Document Upload"]
        O --> P[Aadhaar Verification\n'Verify via DigiLocker' button shown]
        P --> P1{Worker chooses path}
        P1 -->|DigiLocker Primary| P2[Opens DigiLocker in WebView\nWorker logs in + grants consent]
        P2 --> P3{DigiLocker result}
        P3 -->|Verified| P4[✅ Aadhaar Verified\nName auto-populated from e-Aadhaar\naadhaar_verified_via = DIGILOCKER]
        P3 -->|Denied consent or failed| P5[Show fallback option]
        P1 -->|Upload manually fallback| P5
        P5 --> P6[Aadhaar Front photo upload\nJPEG/PNG, max 5MB]
        P6 --> P7[Aadhaar Back photo upload\naadhaar_verified_via = MANUAL\nFlagged for admin visual review]
        P4 --> Q
        P7 --> Q
        Q{Skill Certificate?\nOptional}
        Q -->|Has certificate| R[Upload ITI / Skill Certificate]
        Q -->|Skip| S
        R --> S[Bank Account Details\nAccount no, IFSC, Account holder name]
        S --> T{OR}
        T -->|UPI preferred| U[Enter UPI ID]
        T -->|Bank preferred| S
        U --> V[Selfie Verification\nLive capture — liveness check\nRequired regardless of verification path]
        V --> W[Review all submitted info\nPreview screen]
    end

    subgraph STAGE4["Stage 4 — Submission"]
        X --> Y{Everything correct?}
        Y -->|Edit something| Z[Go back to specific step]
        Z --> X
        Y -->|Submit| AA[Submit for verification\nStatus: PENDING_VERIFICATION]
        AA --> AB[WhatsApp confirmation sent to worker:\n'Your profile is under review.\nWe will notify you in 24–48 hours.']
        AB --> AC[Locked waiting screen\nShows estimated review time]
    end

    subgraph STAGE5["Stage 5 — Admin Review"]
        AC --> AD[Admin sees new worker in\nVerification Queue]
        AD --> AE[Admin reviews:\nProfile, Aadhaar, selfie, skills, area]
        AE --> AF{Admin decision}
        AF -->|APPROVE| AG[Status → ACTIVE\nPush + WhatsApp sent to worker]
        AF -->|REJECT| AH[Status → REJECTED\nRejection reason set]
        AH --> AI[Push + WhatsApp sent to worker:\nReason + what to fix]
        AI --> AJ[Worker can edit and resubmit\nStatus back to PENDING_VERIFICATION]
        AJ --> AD
    end

    subgraph STAGE6["Stage 6 — App Activation"]
        AG --> AK[Worker receives:\n🎉 Congratulations! You are approved]
        AK --> AL[Full app unlocked\nPreviously locked behind gate]
        AL --> AM[Onboarding Tutorial\n3 slides]
        AM --> AN[Slide 1: How to go ONLINE\nToggle to receive jobs]
        AN --> AO[Slide 2: How to accept jobs\n30-second timer explained]
        AO --> AP[Slide 3: How to complete jobs\nStatus update steps]
        AP --> AQ[HOME screen with ONLINE toggle\nStatus: OFFLINE by default]
    end

    subgraph STAGE7["Stage 7 — Going ONLINE"]
        AQ --> AR{Worker toggles ONLINE}
        AR --> AS[Request location permission\nRequired to show nearby jobs]
        AS --> AT{Permission granted?}
        AT -->|Denied| AU[Explain why location needed\nCan't go online without it]
        AT -->|Granted| AV[Worker status: ONLINE\n'Waiting for jobs' screen]
        AV --> AW[Worker visible in admin's\navailable workers list]
        AW --> AX[Ready to receive job notifications!]
    end
```

### Worker Status State Machine
```mermaid
stateDiagram-v2
    [*] --> UNVERIFIED: Account created after OTP
    UNVERIFIED --> PROFILE_INCOMPLETE: Begin profile setup
    PROFILE_INCOMPLETE --> PENDING_VERIFICATION: Submit documents
    PENDING_VERIFICATION --> ACTIVE: Admin approves
    PENDING_VERIFICATION --> REJECTED: Admin rejects with reason
    REJECTED --> PENDING_VERIFICATION: Worker edits and resubmits
    ACTIVE --> SUSPENDED: Admin suspends (complaints/violations)
    SUSPENDED --> ACTIVE: Admin reinstates
    ACTIVE --> [*]: Account deleted
```

### Document Review — Admin View

There are two paths depending on how the worker completed Aadhaar verification.

#### Path A — DigiLocker Verified Worker (No Document Images)

```mermaid
sequenceDiagram
    participant W as Worker App
    participant D as Django API
    participant DL as DigiLocker API
    participant DB as PostgreSQL
    participant S as S3 (File Storage)
    participant A as Admin Panel
    participant WA as WhatsApp API

    Note over W,DL: DigiLocker OAuth already completed in Stage 3
    Note over DB: digilocker_verifications record exists (verified=true)
    Note over DB: worker_kyc.aadhaar_verified_via = 'DIGILOCKER'

    W->>D: POST /api/v1/workers/documents/ (multipart — selfie only)
    D->>D: Validate MIME type, file size ≤ 5MB
    D->>S: Upload selfie to private S3 bucket
    D->>DB: INSERT worker_documents (doc_type=SELFIE, status=PENDING)
    D-->>W: { success }

    W->>D: POST /api/v1/workers/submit-verification/
    D->>DB: UPDATE workers SET status='PENDING_VERIFICATION'
    D-->>W: { success }

    Note over A: Admin opens Worker Verification Queue
    A->>D: GET /api/v1/admin/workers/pending/
    D-->>A: List of PENDING_VERIFICATION workers
    Note over A: Worker shows ✅ DigiLocker Verified badge — no Aadhaar images to review

    A->>D: GET /api/v1/admin/workers/{id}/documents/
    D-->>A: Selfie pre-signed URL + DigiLocker verification record (name, last-4, verified_at)
    Note over A: Admin reviews selfie, skills, service area only

    A->>D: POST /api/v1/admin/workers/{id}/approve/
    D->>DB: UPDATE workers SET status='ACTIVE'
    D->>WA: Send 'worker_approved' WhatsApp template
    D-->>A: { success }
```

#### Path B — Manual Upload Worker (Admin Visual Review Required)

```mermaid
sequenceDiagram
    participant W as Worker App
    participant D as Django API
    participant DB as PostgreSQL
    participant S as S3 (File Storage)
    participant A as Admin Panel
    participant WA as WhatsApp API

    W->>D: POST /api/v1/workers/documents/aadhaar/ (multipart — front + back)
    D->>D: Validate MIME type, file size ≤ 5MB
    D->>S: Upload to private S3 bucket
    D->>DB: INSERT worker_documents (doc_type=AADHAAR_FRONT, status=PENDING)
    D->>DB: INSERT worker_documents (doc_type=AADHAAR_BACK, status=PENDING)
    D->>DB: UPDATE worker_kyc SET aadhaar_verified_via='MANUAL'
    D-->>W: { success }

    Note over A: Worker shows ⚠️ Manual Upload — Review Required badge
    A->>D: GET /api/v1/admin/workers/{id}/documents/
    D-->>A: Signed URLs for Aadhaar front, back, selfie (15-min expiry)
    Note over A: Admin must visually inspect all Aadhaar images

    A->>D: POST /api/v1/admin/workers/{id}/approve/
    D->>DB: UPDATE workers SET status='ACTIVE'
    D->>WA: Send 'worker_approved' WhatsApp template
    D-->>A: { success }
```

### Rejection & Resubmission Loop

```mermaid
flowchart LR
    A[Admin rejects with reason\ne.g. 'Selfie unclear' or\n'Service area not supported'] --> B[Worker gets push + WhatsApp:\nRejection reason shown]
    B --> C[Worker opens app\nSees REJECTED status + reason]
    C --> D[Tap 'Fix and Resubmit']
    D --> E{What was rejected?}
    E -->|Selfie| F[Re-capture selfie live in-app]
    E -->|Skills or profile info| G[Edit profile / skill section]
    E -->|Manual Aadhaar images blurry| H[Re-upload Aadhaar front + back\nOR switch to DigiLocker path]
    E -->|Bank / UPI details| I[Update payment details]
    F --> J[Submit again\nStatus → PENDING_VERIFICATION]
    G --> J
    H --> J
    I --> J
    J --> K[Back in admin review queue\nMarked as 'Resubmission Attempt 2 or 3']
```

> **Note:** Aadhaar-image-quality rejections (blurry photo, cropped corners) only occur for workers who used the manual upload fallback. Workers who verified via DigiLocker cannot be rejected for Aadhaar document quality — the government-verified XML is always valid. This is the primary benefit of DigiLocker adoption.

---

## F-03: Worker Job Acceptance Flow

> **Core mechanic:** 30-second accept timer, like Rapido / Uber driver job requests

### Full Job Flow Diagram
```mermaid
flowchart TD
    A[Admin assigns job to worker\nfrom lead dashboard] --> B[Django sends FCM push notification\n'New Job Alert']
    B --> C[Worker App shows\nJOB ALERT screen — HIGH PRIORITY]
    C --> D[Job Details displayed:\n- Service type\n- Location area\n- Customer name masked\n- Estimated earnings\n- Distance: X km away]
    D --> E{30-second countdown timer}
    E -->|Timer > 0 and ACCEPT tapped| F[Job ACCEPTED\nStatus: ACCEPTED]
    E -->|Timer > 0 and DECLINE tapped| G[Decline reason selection:\n- I'm busy\n- Too far\n- I can't do this service\n- Other]
    G --> H[Job returned to admin queue\nStatus: DECLINED_BY_WORKER]
    E -->|Timer hits 0| I[Auto-decline\nStatus: EXPIRED\nJob returned to admin queue]
    H --> J[Admin reassigns to another worker]
    I --> J
    F --> K[Customer notified via WhatsApp:\n'A worker has been assigned\nThey will contact you shortly']
    K --> L[Worker sees active job screen]
    L --> M[Worker taps 'On the Way']
    M --> N[Customer WhatsApp: '👷 Your worker is on the way!']
    N --> O[Worker arrives at location]
    O --> P[Worker taps 'Arrived at Location']
    P --> Q[Worker taps 'Start Job']
    Q --> R[Status: IN_PROGRESS\nJob timer starts]
    R --> S{Job outcome}
    S -->|Job done| T[Worker taps 'Mark as Complete']
    S -->|Issue at site| U[Worker raises issue\nAdmin notified]
    T --> V[Status: COMPLETED]
    V --> W[Customer WhatsApp:\n'✅ Job completed! Rate your experience']
    W --> X[Customer rating screen\n1-5 stars + comment]
    X --> Y[Rating saved to worker profile\nAvg rating updated]
```

### Job Status State Machine
```mermaid
stateDiagram-v2
    [*] --> ASSIGNED: Admin assigns job
    ASSIGNED --> ACCEPTED: Worker accepts within 30s
    ASSIGNED --> DECLINED: Worker declines
    ASSIGNED --> EXPIRED: 30s timer expires
    DECLINED --> REASSIGNED: Admin assigns new worker
    EXPIRED --> REASSIGNED: Admin assigns new worker
    REASSIGNED --> ASSIGNED: New assignment sent
    ACCEPTED --> ON_THE_WAY: Worker taps On the Way
    ON_THE_WAY --> ARRIVED: Worker taps Arrived
    ARRIVED --> IN_PROGRESS: Worker taps Start Job
    IN_PROGRESS --> COMPLETED: Worker taps Mark Complete
    IN_PROGRESS --> DISPUTED: Worker raises issue
    DISPUTED --> COMPLETED: Admin resolves
    DISPUTED --> CANCELLED: Admin cancels
    COMPLETED --> [*]
    CANCELLED --> [*]
```

### System Sequence: Job Assignment & Notification
```mermaid
sequenceDiagram
    participant A as Admin Panel
    participant D as Django API
    participant DB as PostgreSQL
    participant FCM as Firebase FCM
    participant W as Worker App
    participant WA as WhatsApp API
    participant C as Customer (WhatsApp)

    A->>D: POST /api/v1/admin/bookings/{id}/assign/ {worker_id}
    D->>DB: UPDATE bookings SET worker_id, status='ASSIGNED'
    D->>DB: INSERT booking_status_logs
    D->>FCM: Send HIGH priority push to worker's FCM token
    FCM->>W: Push notification: 'New Job Alert 🔔'
    W->>W: Show 30-second countdown job card
    W->>D: POST /api/v1/jobs/{id}/accept/
    D->>DB: UPDATE booking status='ACCEPTED'
    D->>WA: Send 'worker_assigned' template to customer
    WA->>C: WhatsApp: 'Worker assigned for your booking VSH-0042'
    D-->>W: { success, job_details }
    W->>W: Show active job screen
```

---

## F-04: Admin Lead Management Flow

### Full Admin Lead Flow
```mermaid
flowchart TD
    A([New booking submitted\nby customer]) --> B[Lead appears in Admin Dashboard\nStatus: NEW / PENDING]
    B --> C[Admin gets notification:\nEmail + WhatsApp alert]
    C --> D[Admin opens Lead Details:\nCustomer name, phone, service, date, location, notes]
    D --> E{Lead quality check}
    E -->|Spam / test| F[Mark as SPAM\nArchive lead]
    E -->|Valid lead| G[Admin filters Available Workers:\nBy skill + city/area]
    G --> H{Workers available ONLINE?}
    H -->|No workers online| I[Admin calls worker manually\nor waits for worker to come online]
    I --> G
    H -->|Workers online| J[Admin views worker cards:\nName, Rating, Distance, Last active]
    J --> K[Admin selects best-fit worker\nTap 'Assign']
    K --> L[30-sec job notification sent\nto Worker App via FCM]
    L --> M{Worker response}
    M -->|Accepts| N[Lead status: ASSIGNED\nCustomer auto-notified via WhatsApp]
    M -->|Declines| O[Admin notified of decline\nReason shown]
    O --> G
    M -->|Timer expires| P[Admin notified of timeout]
    P --> G
    N --> Q[Admin monitors job progress\nCan see status updates in real-time]
    Q --> R{Job outcome}
    R -->|Completed| S[Lead status: COMPLETED\nWorker rating requested from customer]
    R -->|Issue raised| T[Admin mediates\nSees issue notes from worker]
    T --> U{Resolution}
    U -->|Resolved| S
    U -->|Cancel| V[Lead status: CANCELLED\nRefund logic if payment taken]
    S --> W[Admin closes lead\nEnters outcome notes]
    W --> X[Lead archived in history]
```

### Lead Status State Machine
```mermaid
stateDiagram-v2
    [*] --> NEW: Customer submits booking
    NEW --> VIEWED: Admin opens lead
    VIEWED --> SPAM: Admin marks as spam
    VIEWED --> ASSIGNED: Admin assigns worker
    ASSIGNED --> IN_PROGRESS: Worker starts job
    IN_PROGRESS --> COMPLETED: Worker marks complete
    IN_PROGRESS --> DISPUTED: Worker/customer raises issue
    DISPUTED --> COMPLETED: Admin resolves
    DISPUTED --> CANCELLED: Admin cancels
    COMPLETED --> CLOSED: Admin closes lead
    SPAM --> [*]
    CANCELLED --> [*]
    CLOSED --> [*]
```

---

## F-05: New Customer Onboarding (Web)

### First Visit to Booking Confirmed
```mermaid
flowchart TD
    A([Customer lands on website\nFirst visit — no prior data]) --> B[Hero Banner: 'All services at your doorstep'\nCTA: Browse Services]
    B --> C{Customer action}
    C -->|Browses freely| D[Explore categories\nNo account needed]
    C -->|Clicks WhatsApp| E[WhatsApp chat opens\nNo account needed]
    D --> F[Finds service\nTaps 'Book Now']
    F --> G[Booking form opens\nName, Phone, Service, Date, Location]
    G --> H[Customer fills form]
    H --> I[Submit form\nPhone captured for first time]
    I --> J[OTP sent to entered phone number]
    J --> K[OTP screen\n'Verify your number to confirm booking']
    K --> L[Customer enters OTP]
    L --> M[OTP verified\nAccount created silently]
    M --> N[Phone stored in localStorage\n'vsh_users' key]
    N --> O[Booking confirmed!\nVSH-XXXX generated]
    O --> P[WhatsApp message sent:\n'Welcome to VSolveHub!\nYour booking VSH-XXXX is confirmed.']

    subgraph "Returning Visit"
        Q([Customer returns to website]) --> R{Phone in localStorage?}
        R -->|Yes| S[Skip OTP on next booking\nDirectly to confirm]
        R -->|No / different device| T[Treated as new user\nOTP required again]
    end
```

---

## F-06: Equipment Rental Enquiry Flow

> Equipment rental is **enquiry-based** — not instant booking. Availability and pricing are confirmed manually by admin because inventory varies.

```mermaid
flowchart TD
    A([Customer browses 'Equipment Rental' category]) --> B[See sub-categories:\nStage Setup, Sound Systems, Shamiana,\nChairs & Tables, Generators, LED Screens]
    B --> C[Select equipment type\ne.g. 'Sound System Rental']
    C --> D[Equipment detail page:\nDescription, typical pricing range, availability note]
    D --> E[Rental Enquiry Form:\n- Event type\n- Event date & time\n- Event location\n- Duration needed\n- Quantity required\n- Contact name & phone\n- Special requirements]
    E --> F[Submit enquiry\nPOST /api/v1/bookings/ with type=RENTAL_ENQUIRY]
    F --> G[Enquiry reference generated\nVSH-R-XXXX]
    G --> H[WhatsApp sent to customer:\n'Your rental enquiry is received.\nOur team will confirm within 2 hours.']
    H --> I[Admin sees rental enquiry\nTagged as RENTAL type in dashboard]
    I --> J[Admin checks equipment inventory\nmanually]
    J --> K{Available for date?}
    K -->|Available| L[Admin calls/WhatsApps customer\nConfirms pricing and logistics]
    L --> M[Customer agrees\nBooking confirmed manually]
    M --> N[Admin updates enquiry status\nto CONFIRMED in dashboard]
    K -->|Not available| O[Admin informs customer\nSuggests alternative date or equipment]
    O --> P{Customer accepts alternative?}
    P -->|Yes| L
    P -->|No| Q[Enquiry marked CANCELLED]
```

---

## F-07: Worker Web Registration Flow

> Web registration is a **lead capture form only**. Full onboarding happens in the Worker App.

```mermaid
flowchart TD
    A([Worker visits website\nSees 'Join as Worker' or 'Job Opportunities']) --> B[Landing section:\nBenefits, how it works, earnings potential]
    B --> C[Registration Form:\n- Full name\n- Mobile number\n- Primary skill / trade\n- Years of experience\n- City / Area\n- Availability: Full-time / Part-time]
    C --> D[Submit form]
    D --> E[Data stored as 'Worker Applicant'\nin admin panel]
    E --> F[WhatsApp sent to worker:\n'Thanks for registering!\nOur team will contact you within 24 hours.']
    F --> G[Admin sees new applicant\nin Worker Management section]
    G --> H[Admin reviews application]
    H --> I{Decision}
    I -->|Shortlisted| J[Admin contacts via WhatsApp/phone\nInterview scheduled]
    J --> K[Worker passes interview]
    K --> L[Admin sends Worker App download link\nvia WhatsApp]
    L --> M[Worker downloads app\nCompletes full onboarding → F-02]
    I -->|Not suitable now| N[Admin marks 'On Hold'\nNotifies worker politely]
```

---

## Flow Cross-Reference

| Flow | Related Flows | Key APIs |
|------|-------------|---------|
| F-01 Customer Booking | F-04 Admin Lead Mgmt | POST /bookings/, GET /bookings/:ref, POST /auth/otp/ |
| F-02 Worker Onboarding | F-03 Job Acceptance | POST /workers/register, POST /workers/documents/, POST /admin/workers/:id/approve |
| F-03 Job Acceptance | F-01 (customer sees status update), F-04 | POST /jobs/:id/accept, PATCH /jobs/:id/status |
| F-04 Admin Lead Mgmt | F-01, F-02, F-03 | GET /admin/leads/, POST /admin/bookings/:id/assign/ |
| F-06 Equipment Rental | F-04 | POST /bookings/ (type=RENTAL_ENQUIRY) |
