# Security Guide — Wedding Planner Ethiopia

## Principles

1. Never rely only on hiding UI for authorization.
2. Firebase Security Rules must enforce access.
3. Do not ship open test-mode rules to production.
4. Payment and guest data are sensitive.

## Roles

| Role | Access |
|------|--------|
| couple | Own wedding, guests, budget, bookings, payments, invitations |
| vendor | Own vendor profiles, services, packages, related bookings/print orders |
| admin | Users, vendor verification, platform config, reports, templates |

## Deploy rules

```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
```

Rules file: `firebase/firestore.rules`

## Known production hardenings (next steps)

Fixed in `firebase/firestore.rules` on 2026-11-30 (deploy the file, do not
only edit it locally):

1. **Users / role escalation** — self-update must keep the existing role;
   self-registration can only create `couple`/`vendor`, never `admin`.
2. **Booking updates** — couples may only cancel their own booking;
   a vendor may only update a booking for a vendor profile they own,
   and only `status`/`updatedAt`/`vendorMessage`.
3. **Public RSVP updates** — unauthenticated updates are narrowed to
   RSVP fields only (`status` opened/responded + answer fields).
   A Cloud Function is still the ideal long-term home for RSVP.
4. **Firebase Storage** — `firebase/storage.rules` now denies all access;
   photos live in Cloudinary, so Storage must never be deployed open.

Still open:

1. **Notifications create** — restrict to Cloud Functions or validated server-side.
2. **Payments vendor read** — add `vendorOwnerId` or secure query pattern.
3. **App Check** — enable Firebase App Check for production clients.
4. **Account deletion** — no in-app delete-account flow yet; Play Store
   requires one for apps that offer account creation.

## Admin bootstrap

1. Register a user.
2. Set `users/{uid}.role` = `admin` in Firestore console (once).
3. Re-login.

## Client notes

- Role is persisted to Firestore `users` on register/sign-in, and the
  Firestore document is the source of truth. Auth `photoURL` is only a
  fallback carrier for a session before that document is read.
