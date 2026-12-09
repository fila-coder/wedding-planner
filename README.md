# Wedding Planner Ethiopia

Plan an Ethiopian wedding in one app: couples organise their wedding, vendors
show their work and take bookings, and everything — budget, timeline, guests,
payments — stays in sync.

Built by **Erkab Designs** — erkabdesigns@gmail.com

Live web version (testing): https://erkab-wedding-planner.web.app

> Status: in testing, not yet production-ready. See
> [`docs/PRODUCTION_RELEASE.md`](docs/PRODUCTION_RELEASE.md).

## What it does

### For couples

- Create a wedding and plan around one date, with English and Amharic
  throughout the app.
- **Invitations:** design an invitation card with your own photo, share a
  link or QR code, and collect RSVPs. A general link lets anyone answer; an
  individual link locks the answer to one named guest. Repeat answers from
  the same name update the first answer instead of adding a duplicate guest.
- **Guests:** guest list with sides (bride / groom), RSVP status, and counts
  that update from invitation answers.
- **Budget:** set a total budget and per-category allocations, record
  expenses, and see what is left. Accepted payments to vendors count as
  expenses automatically, so a service is never counted twice.
- **Timeline:** a starter checklist (venue, decorations, photography, cake,
  music/DJ, videography, transport, and more). When a payment for a service
  is accepted, the matching task moves forward: half paid shows the task
  half done, fully paid checks it off.
- **Bookings:** request a booking from a vendor, see the vendor's listed
  price, and keep the price you actually agreed after visiting in the
  payment record only — the booking itself never changes price.
- **Payments:** record a payment to a vendor. The other side accepts or
  rejects it. Only an accepted payment counts toward the budget and the
  timeline. A receipt photo is optional.
- **Wedding Day Mode:** the day's schedule, tasks, vendor contacts, and
  payments in one place.

### For vendors

- Create a marketplace profile with photos of previous work (up to 3),
  services and packages with listed fees, address, and optional TikTok,
  Instagram, and Facebook links. Links open in the social app when it is
  installed, otherwise in the browser.
- Accept or reject booking requests, and accept or reject payment records
  from couples.
- Your phone number and email stay hidden until a couple sends a booking
  request.
- **Subscription:** a listing stays visible with an active subscription
  (monthly / yearly, prices set in Firestore — see Configuration). A new
  vendor gets a 14-day trial plus 3 days' grace. You pay Erkab outside the
  app, submit the transaction ID, and an admin approves it.

### For admins

- Admin dashboard with platform stats, content reports, and vendor
  subscription approvals.
- A payment fix screen to correct a payment record (amount, method, status,
  note) or delete one.
- Users can delete their own account from Settings. Deletion removes their
  Auth account and all of their Firestore data. Photo files stored on
  Cloudinary are not deleted by this — only their links are removed (see
  Privacy).

## Tech stack

- **Flutter** (Dart) with Riverpod state management and go_router navigation.
- **Firebase Auth** — email/password, Google, and phone sign-in.
- **Cloud Firestore** — all app data, including photo URLs.
- **Cloudinary** — photo files (Firebase Storage is not used, because the
  free Firebase plan has no storage bucket). Only URLs are stored in
  Firestore.
- **flutter_localizations** — English and Amharic (`l10n/` ARB files,
  generated code in `lib/l10n/`).

## Getting started

Requirements: Flutter 3.35+ (Dart 3.7+), a Firebase project, and a
Cloudinary account.

```bash
flutter pub get
flutter gen-l10n
flutter run
```

### 1. Firebase

This repo does not include `lib/firebase_options.dart` — it is generated for
your own Firebase project and differs per machine:

```bash
flutterfire configure
```

Enable in the Firebase console: Authentication (Email/Password, Google,
Phone) and Cloud Firestore. Then deploy the rules and indexes:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

Publish rules only after reviewing them — see `firebase/firestore.rules`
and [`docs/SECURITY.md`](docs/SECURITY.md).

### 2. Cloudinary

In `lib/core/utils/image_upload_service.dart`, set your own values in
`CloudinaryConfig`:

- `cloudName` — your Cloudinary cloud name.
- `uploadPreset` — an **unsigned** upload preset.

Never put the Cloudinary API secret in the app. Unsigned uploads are used
for the first launch; signed uploads need a backend and are later work.

### 3. Localisation

New text goes in `l10n/app_en.arb` and `l10n/app_am.arb`, then regenerate:

```bash
flutter gen-l10n
```

Do not hand-edit the generated files in `lib/l10n/`.

### 4. Build for web (Windows note)

On Windows, Smart App Control can block the plain web build at
`font-subset.exe`. Use:

```bash
flutter build web --release --no-tree-shake-icons
```

### 5. Launcher icon

The launcher icon source is `assets/icon/app_icon.png`. Regenerate the
platform icons with:

```bash
dart run flutter_launcher_icons
```

## Configuration

- **Vendor subscription prices, trial, and grace period** live in Firestore
  at `platform_config/subscription`, so prices can change without a new
  build. Erkab's receiving-payment details are stored only there — never in
  code.
- **Vendor fee ranges** are per vendor; each service or package has one
  listed fee. Only the vendor who owns a service can change its price.
- **Commission is off.** Vendors pay only the subscription; no commission
  is charged on payments.

## Project structure

```text
lib/
  core/        constants, router, theme, localisation, utilities
  features/
    admin/         dashboard, payment fix screen, content reports
    auth/          email, Google, and phone sign-in; role selection
    bookings/      booking requests and booking cards
    budget/        allocations, expenses, budget summary
    dashboard/     couple home screen
    guests/        guest list and RSVP status
    invitations/   cards, links, QR, RSVP answers
    notifications/ in-app notifications
    payments/      payment records and two-side confirmation
    printing/      invitation print orders
    settings/      settings, delete account, privacy policy
    subscriptions/ vendor subscription status and payment submission
    timeline/      tasks and payment-based auto-check
    vendors/       marketplace, profiles, services, packages
    wedding/       wedding details
    wedding_day/   wedding-day mode
    welcome/       welcome screen
  l10n/          generated localisations (do not hand-edit)
  main.dart
firebase/
  firestore.rules         Firestore security rules
  firestore.indexes.json  composite indexes
  privacy.html            standalone privacy policy page
l10n/                    English and Amharic strings
docs/                    testing, security, and release guides
```

## Privacy

The privacy policy is inside the app (Settings → Privacy Policy) and as a
standalone page at `firebase/privacy.html`. The hosted policy URL is
https://erkab-wedding-planner.web.app/#/privacy-policy

In short: the app collects the account, wedding, guest, booking, and
payment details the user enters, plus the photos they upload. Photos are
stored on Cloudinary; everything else is stored in Firestore. Payments are
recorded between the couple and the vendor — the app takes no payment
itself. Deleting an account removes the Auth user and all Firestore data;
Cloudinary photo files must be removed separately on request
(erkabdesigns@gmail.com).

## Docs

- [`docs/TESTING.md`](docs/TESTING.md) — how verification is done.
- [`docs/SECURITY.md`](docs/SECURITY.md) — rules and security notes.
- [`docs/PRODUCTION_RELEASE.md`](docs/PRODUCTION_RELEASE.md) — release
  checklist, including release signing (debug keys are for testing only;
  the Play Store needs a release keystore).
- [`docs/FIXES_2026-11-30.md`](docs/FIXES_2026-11-30.md) — history of an
  earlier fix round.
