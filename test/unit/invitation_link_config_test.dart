import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/core/constants/invitation_link_config.dart';

void main() {
  test('linkForCode uppercases and builds URL', () {
    final link = InvitationLinkConfig.linkForCode('abc123xy');
    expect(link, contains('ABC123XY'));
    expect(link, startsWith(InvitationLinkConfig.baseUrl));
  });

  test('appRouteForCode', () {
    expect(InvitationLinkConfig.appRouteForCode('code1'), '/rsvp/CODE1');
  });
}
