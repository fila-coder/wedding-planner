# Testing Guide

## Commands

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter test test/unit/
```

## Unit tests included

| File | Coverage |
|------|----------|
| `test/unit/commission_config_test.dart` | 1%/2% commission business model |
| `test/unit/user_role_test.dart` | Role enum |
| `test/unit/guest_rsvp_status_test.dart` | Guest side/RSVP enums |
| `test/unit/payment_status_test.dart` | Payment/booking/invitation statuses |
| `test/unit/invitation_link_config_test.dart` | RSVP link builder |
| `test/widget_test.dart` | App boots under ProviderScope |

## Manual module checklist

Use after each feature deploy:

1. Auth: register couple + vendor, sign out/in, locale persists
2. Wedding create + dashboard
3. Budget allocations/expenses
4. Marketplace + book vendor
5. Timeline tasks
6. Guests + invitations + RSVP code
7. Payments commission breakdown
8. Vendor dashboard
9. Admin verify + rates
10. Print order
11. Wedding day mode

## CI suggestion

```yaml
# Example GitHub Actions fragment
- run: flutter pub get
- run: flutter gen-l10n
- run: flutter analyze
- run: flutter test
```
