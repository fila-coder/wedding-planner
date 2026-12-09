import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/subscriptions/presentation/widgets/subscription_status_card.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6);
  test('pending approval always shows the card', () {
    expect(
      subscriptionCardHidden(
        hasPending: true,
        validUntil: now.add(const Duration(days: 30)),
        now: now,
      ),
      isFalse,
    );
  });

  test('paid with more than 7 days left hides the card', () {
    expect(
      subscriptionCardHidden(
        hasPending: false,
        validUntil: now.add(const Duration(days: 30)),
        now: now,
      ),
      isTrue,
    );
  });

  test('paid with 7 days or fewer left shows the card', () {
    expect(
      subscriptionCardHidden(
        hasPending: false,
        validUntil: now.add(const Duration(days: 7)),
        now: now,
      ),
      isFalse,
    );
    expect(
      subscriptionCardHidden(
        hasPending: false,
        validUntil: now.add(const Duration(days: 3)),
        now: now,
      ),
      isFalse,
    );
  });

  test('no paid period always shows the card', () {
    expect(
      subscriptionCardHidden(
        hasPending: false,
        validUntil: null,
        now: now,
      ),
      isFalse,
    );
  });
}
