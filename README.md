# Wedding Planner Ethiopia 🇪🇹

**Developed & Powered by Erkab Designs** — erkabdesigns@gmail.com

**Modules 1–20 complete** (MVP feature set + production hardening package)

## Module 19 review
- Wedding Day Mode: schedule, tasks, vendor contacts, payments, emergency
- Optional ceremony/reception/emergency fields on Wedding

## Module 20 — Testing, Security, Performance, Production

### Testing
- Unit tests: commission model, enums, invitation links
- Widget smoke test
- See `docs/TESTING.md`

### Security
- Production-oriented `firebase/firestore.rules`
- Indexes: `firebase/firestore.indexes.json`
- Guide: `docs/SECURITY.md`

### Performance
- Query limits, list UIs, documented N+1 caveats

### Release
- Checklist: `docs/PRODUCTION_RELEASE.md`
- App version `1.0.0+20`

## Run

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

Deploy rules:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```
