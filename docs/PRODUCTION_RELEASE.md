# Production Release Checklist — Module 20

## 1. Configuration

- [ ] Set Cloudinary `cloudName` + unsigned `uploadPreset` in
      `lib/core/utils/image_upload_service.dart` (uploads fail until set)
- [ ] `flutterfire configure` for production Firebase project
- [ ] Enable Email/Password Authentication
- [ ] Create Firestore database (production mode + deploy rules)
- [ ] Deploy `firebase/firestore.rules` and indexes
- [ ] Do NOT deploy `firebase/storage.rules` as an upload store — it now
      denies all access on purpose; photos use Cloudinary
- [ ] Set `InvitationLinkConfig.baseUrl` to real domain
- [ ] Configure App Links / Universal Links if using RSVP web links
- [ ] Review commission rates in Admin → saved to `platform_config/main`

## 2. Security

- [ ] Deploy security rules (never leave test mode open)
- [ ] Bootstrap first admin user
- [ ] Enable App Check (recommended)
- [ ] Review public invitation read/update surface

## 3. Quality

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

- [ ] `flutter analyze` clean (or only accepted infos)
- [ ] `flutter test` passes
- [ ] Manual smoke: register couple, create wedding, budget, vendor, booking, RSVP, payment, wedding day mode
- [ ] Manual smoke: vendor profile + booking accept
- [ ] Manual smoke: admin stats + verify vendor + commission edit

## 4. Performance

- Lists use `ListView` / limited Firestore queries (`limit`)
- Avoid N+1 where possible; Wedding Day Mode may load vendor phones per booking (OK for small lists)
- Prefer pagination if marketplace grows large
- Images: use compressed storage paths when Storage is added

## 5. Localization

- [ ] Amharic + English verified on key screens
- [ ] `flutter gen-l10n` after ARB changes

## 6. Store release

- [ ] App icons & splash
- [ ] Privacy policy URL
- [ ] Android: signing key, package name, Play Console
- [ ] iOS: bundle id, certificates, App Store Connect
- [ ] Version bump in `pubspec.yaml`

## 7. Monitoring

- [ ] Firebase Crashlytics (optional add-on)
- [ ] Analytics (optional)
- [ ] Budget alerts on Firebase usage

## Version

Current app version: see `pubspec.yaml` (`1.0.0+20`).
