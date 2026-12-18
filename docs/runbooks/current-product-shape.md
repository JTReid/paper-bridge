# Current Product Shape Runbook

This runbook defines the PaperBridge behavior that exists in the Rails app
today and should be reflected by local harness commands.

Use this runbook to decide whether a harness change belongs to the current
product surface. Future requirements from the product PDFs should not become
operational harness checks until matching implementation exists.

## Implemented Product Surface

- Public home page with signed-out entry actions and signed-in dashboard access.
- The public homepage's Meet PaperBridge action opens the commercial in a
  responsive video dialog, loads media on demand, and stops playback on close
  or navigation. See [Meet PaperBridge Video](marketing-video.md).
- Devise email/password registration and sign-in.
- Password reset with PaperBridge-styled "Forgot your password?" and "Change
  your password" pages, and a branded reset email sent as both HTML and plain
  text. The email greets the user by name and states the link's expiry
  (`Devise.reset_password_within`, currently 6 hours).
- Registration-created family accounts with an admin `AccountMembership`.
- `MAX_ACCOUNTS` caps the total number of accounts signup can create. At the
  cap, the signup page shows "Maximum accounts reached. Contact an admin for
  instructions." in place of the form, and submissions create nothing. Unset or
  not a whole number means no cap; `0` closes signup. Accounts created in the
  console are not blocked. The check is not locked, so simultaneous signups at
  the last opening can exceed the cap slightly.
- A six-step first-run setup tour for new account admins. It starts on the first
  empty Dashboard reached with product access, then guides Profile
  creation, Documents, upload, and the first Ask PaperBridge question without
  changing or gating those workflows.
- Account-scoped dashboard and dependent profile workspace navigation.
- Family calendar with persisted, profile-owned appointment creation, a
  Sunday-start desktop month grid, a phone-friendly monthly agenda,
  previous/next/today navigation, appointment details with editing and confirmed
  deletion, on-demand appointment-detail email delivery, and an upcoming-appointments dashboard
  list. The account navigation opens the calendar as a full page. Inside a
  profile workspace, the same calendar opens in a large panel without replacing
  the page underneath. It shows the whole family's appointments and starts the
  add form with the current profile selected while still allowing another
  profile to be chosen. Edit switches the existing appointment dialog to a
  prefilled profile, date/time, and description form with Save changes and
  Cancel. Validation errors retain the attempted values inside that dialog;
  Cancel returns to the saved details. Saving refreshes the calendar at the
  updated appointment's month. Deletion requires confirmation and refreshes
  the viewed month, including its count, desktop grid, and phone agenda.
  Both actions stay inside the family account and preserve the surrounding
  calendar panel and unfinished profile work.
- Dependent profile listing, display, create, edit, update, and destroy paths,
  with required first and last names, optional date of birth and notes on
  both create and edit, plus confirmed deletion from the edit page. Grade and
  school are absent from both forms. Profiles with documents must
  have those documents removed first. Includes optional JPEG, PNG, or WebP
  avatar uploads up to 5 MB, initials fallbacks, and account-scoped display
  through temporary storage URLs. See [Profile Management](profile-management.md)
  for the separate legacy-name backfill and deletion behavior.
- Document upload, listing, case-insensitive original-filename search, category
  filtering, file-only upload, show, edit, update, and destroy
  paths. Processing supports text-like files, PDFs, and one JPEG, PNG, WebP, HEIC,
  HEIF, or TIFF image per document; HEIC/HEIF and TIFF uploads are converted to
  JPEG before Active Storage persistence.
- Upload selection supports individual removal and Clear selection, with no
  application file-count cap. Duplicate contents in the
  same profile are rejected without overwrites; unique files still upload.
  Single and batch uploads return to the profile's Documents list. Category and
  description are generated once during initial processing and editable
  afterward; retries preserve them. Other file types, including Word, are saved
  as Stored—not processed, downloadable with immediately editable metadata,
  without entering the AI pipeline. See [Document Uploads](document-uploads.md).
- Saved document selection supports selecting all currently shown rows, clearing
  the selection, and bulk deletion. Sharing is one document at a time from each
  row's share button. Deletion confirms the original
  filenames in a native modal dialog, keeps keyboard focus off the background,
  and returns to the active filename/category filters. Only documents in the
  current account and profile can be deleted.
- Document processing status, summary, readiness, file-detail rendering, and a
  prominent original-file action that opens PDFs in a new tab and downloads
  other formats.
- Separate GPT-backed image ingestion that extracts text, classifies the
  document, creates search chunks, and stores pgvector embeddings.
- Care team contacts for a dependent, backed by `CareTeamMembership`, with
  required name, role, and email plus an optional phone number. Adding a contact
  saves their details for the family and document-sharing recipient picker;
  it creates no login, invitation email, or record access.
- Dependent-scoped AI assistant with durable question submission,
  queued/processing/completed/failed states, background execution, final Turbo
  replacement, progressive plain-text answer drafts that scroll into view
  when they first appear on shorter screens, immediate progress,
  honest wait-time guidance, duplicate-submit locking, and reload-safe answers.
- Account-scoped and category-scoped vector search authorization.
- Private saved-answer research libraries within each profile, with editable
  titles and notes, source snapshots, generated/saved dates, text search, and
  named meeting preparations that reuse and order saved answers. A searchable
  checklist adds answers in batches. Meeting pages filter loaded answers locally
  and preserve searches, open answers, and the user's place when answers are
  added, removed, or reordered. Saving and organizing do not run AI;
  printing and PDF export are excluded. See
  [Saved Answers And Meeting Preparation](saved-answers.md).
- Email-based document sharing through `ShareEvent`, `SharedDocument`, and
  `DocumentShareMailer`.
- Account-level Stripe billing foundation with `BillingSubscription`, hosted
  Stripe Checkout and Customer Portal session endpoints, StripeEvent webhook
  subscription sync, a locked post-Checkout dashboard state that refreshes from
  an account-scoped Turbo broadcast, signed-in account subscription enforcement,
  a reusable `require_subscription!` controller gate, and a super-admin account
  billing overview.
- Console-managed non-billable accounts have product access and unlimited
  managed profiles under their normal account roles. Billing is informational;
  Checkout and Portal requests do not call Stripe. Revoking the flag restores
  normal subscription and allowance rules. The existing admin overview labels
  these accounts **Non-billable**, without an editing control.
- Managed-profile subscription pricing: $25 USD/month includes five profiles,
  plus $5/month each beyond five, selected in hosted Checkout. Dedicated hosted
  Portal configuration handles prorated increases and renewal-time decreases.
  Webhook-synchronized allowances block only new profile creation at capacity;
  legacy subscriptions and existing over-limit data are preserved. See
  [Billing](billing.md) for test setup and the separate production rollout.
- Founders-only Admin Dashboard at `/admin/dashboard`, limited to super admins.
  It shows live platform-wide totals: families against the 4,000 goal, new
  families, signup spots left when `MAX_ACCOUNTS` is set, profiles, Care
  Teams (profiles with at least one saved member, plus the member total),
  active families, documents, questions, documents shared by email, and failed
  documents. A family is any account with product access, and accounts with a
  super admin member are left out. Active means a document upload or question
  in the last 30 days. It shows no names, filenames, or per-family detail.

## Family-Facing Language

Customer pages use language intended for a parent or caregiver rather than
describing the implementation:

- People whose records are managed are called **Profiles**.
- Care Team uses **Add Member** and contact details, without invitation status
  or document-access controls.
- The question-and-answer feature is called **Ask PaperBridge**. The page still
  explains that answers are AI-generated and should be verified.
- Supporting records shown with an answer are called **Sources**.
- Numbered sources open the original PDF at the cited page after PaperBridge
  rechecks access to the document.
- Document states are **Uploaded**, **Getting ready**, **Preparing**, **Ready**,
  and **Needs attention**.
- Failed supported documents offer **Retry processing** on their detail page.
  It uses the saved original, keeps the document and saved research, and
  rebuilds generated results. Successfully generated summaries remain visible
  after a later stage fails, until the retry worker clears them for rebuilding.
  A new summary is available as soon as it is generated; Ask PaperBridge
  retrieval requires the document to finish processing successfully.
- Internal concepts such as chunks, embeddings, retrieval, run identifiers,
  MIME types, and raw service errors are not shown on family-facing pages.
- Extracted document text remains internal; families open the original file
  instead of reviewing processing fragments.
- Internal failures are logged for diagnosis while the interface gives a short,
  actionable message.

## First-Run Setup Tour

The setup tour is browser guidance, not a second onboarding workflow. Driver.js
highlights the existing Rails controls, and each link or form continues to use
its normal Turbo request. Link milestones advance when the user follows the
highlighted link. Profile creation, document upload, and question submission
advance only after the real form succeeds, so validation errors stay on the
same milestone.

Typing hides a visible tour tooltip without refocusing an input that already
has focus. If no tooltip is showing, typing leaves focus alone. This preserves
keyboard entry in native date fields, including four-digit years.

The tour has six customer-facing milestones:

1. Create a Profile.
2. Open that Profile's Documents.
3. Open Add Documents.
4. Choose and upload one or more files.
5. Open Ask PaperBridge from Documents after either a single or batch upload.
6. Submit a suggested or custom question.

Only an account admin with product access and no Profiles is eligible for
automatic start. Product access includes non-billable accounts.
Progress is stored as a version, status, and phase in account-scoped browser
`localStorage`; it never stores Profile names, file names, or question text.
Closing or pressing Escape stores `dismissed` in that browser. Completion stores
`completed`.

Every milestone except creating the first Profile shows **Skip step**, because
nothing after it works without a Profile. On a link milestone, Skip follows the
highlighted link exactly as clicking it would. On the upload milestone, Skip
returns to Documents without uploading and shows the Ask PaperBridge milestone.
On a document page, Skip on that milestone goes straight to Ask PaperBridge.
On the last milestone, Skip completes the tour. **Replay setup tour** in the account menu resets progress and starts
from Dashboard; when a Profile already exists, replay starts by opening it
instead of prompting for a duplicate.

The tour may tell customers to wait for a document to say **Ready** before
asking for the best answer, but it does not block early access to Ask
PaperBridge. Missing targets leave progress unchanged, unrelated pages stay
quiet, and Turbo page caching removes any active overlay before caching.

## Not Current Harness Scope

These areas are product requirements or future shape, but they are not current
operational harness contracts because the app does not implement them yet:

- Additional pricing plans, multi-plan entitlements, invoice history
  screens, taxes, coupons, and dunning workflows beyond Stripe's hosted pages.
- Appointment reminders, recurring events, and external calendar integrations.
- In-app notification persistence and notification preferences.
- Audit-log persistence, querying, and exports.
- Tokenized external document links with expiration, password protection,
  revocation, and access tracking.
- Document version history, soft-delete retention, restore, and purge.
- Mobile app behavior.
- Native DOC/DOCX, RTF, and XLS/XLSX processing.
- Image OCR and verification passes, handwriting-specific model routing,
  region-level citations, prescription-specific structured fields, and
  multi-image documents.

## Validation

For current product shape checks:

```bash
ruby scripts/paper_bridge_harness.rb static
ruby scripts/paper_bridge_harness.rb calendar
ruby scripts/paper_bridge_harness.rb document-ui
ruby scripts/paper_bridge_harness.rb saved-answers
ruby scripts/paper_bridge_harness.rb product
ruby scripts/paper_bridge_qa_harness.rb workflow profiles
ruby scripts/paper_bridge_qa_harness.rb workflow onboarding
ruby scripts/paper_bridge_qa_harness.rb workflow saved-answers
```

Before broader product-shape or runbook changes:

```bash
ruby scripts/paper_bridge_harness.rb review
```
