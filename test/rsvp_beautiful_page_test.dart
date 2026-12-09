import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/invitation_status.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/models/rsvp_response.dart';
import 'package:wedding_planner_ethiopia/features/invitations/domain/repositories/invitation_repository.dart';
import 'package:wedding_planner_ethiopia/features/invitations/presentation/providers/invitation_provider.dart';
import 'package:wedding_planner_ethiopia/features/invitations/presentation/screens/rsvp_screen.dart';
import 'package:wedding_planner_ethiopia/features/wedding/presentation/providers/wedding_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class _FakeInvitationRepository implements InvitationRepository {
  _FakeInvitationRepository(this.invitation);
  final Invitation invitation;

  @override
  Future<List<Invitation>> getInvitations(String weddingId) async => [invitation];

  @override
  Future<Invitation?> getByCode(String code) async => invitation;

  @override
  Future<Invitation> createInvitation(Invitation invitation) async => invitation;

  @override
  Future<void> updateStatus({
    required String invitationId,
    required InvitationStatus status,
    String? respondedStatus,
    String? responderName,
    int? plusOnes,
  }) async {}

  @override
  Future<void> addResponse(RsvpResponse response) async {}

  @override
  Future<List<RsvpResponse>> getResponses(String invitationId) async =>
      const [];
}

void main() {
  testWidgets('guest RSVP page shows invitation snapshot card without login', (tester) async {
    final invitation = Invitation(
      id: 'inv1',
      weddingId: 'w1',
      ownerId: 'u1',
      code: 'N53SDHCG',
      status: InvitationStatus.sent,
      guestName: 'Test Guest',
      message: 'Welcome!',
      brideName: 'Samrawit',
      groomName: 'Sebebe',
      weddingDate: DateTime(2027, 4, 25),
      city: 'Addis Ababa',
      venueName: 'Grand Hall',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          invitationRepositoryProvider.overrideWithValue(
            _FakeInvitationRepository(invitation),
          ),
          // Guest: no signed-in wedding.
          currentWeddingProvider.overrideWith((ref) async => null),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: RsvpScreen(initialCode: 'N53SDHCG'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Samrawit & Sebebe'), findsOneWidget);
    expect(find.text('Addis Ababa · Grand Hall'), findsOneWidget);
    expect(find.textContaining('Test Guest'), findsWidgets);
    expect(find.text('Welcome!'), findsOneWidget);
    // RSVP form is still present below the card.
    expect(find.text('Submit RSVP'), findsOneWidget);
    expect(find.text('Attending'), findsOneWidget);
  });

  testWidgets('individual invitation locks the name field to that guest', (tester) async {
    final invitation = Invitation(
      id: 'inv1',
      weddingId: 'w1',
      ownerId: 'u1',
      code: 'ABC12345',
      status: InvitationStatus.sent,
      guestName: 'Test Guest',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          invitationRepositoryProvider.overrideWithValue(
            _FakeInvitationRepository(invitation),
          ),
          currentWeddingProvider.overrideWith((ref) async => null),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: RsvpScreen(initialCode: 'ABC12345'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final nameField = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(nameField.enabled, isFalse);
    expect(nameField.controller?.text, 'Test Guest');
  });

  testWidgets('general invitation leaves the name field editable', (tester) async {
    final invitation = Invitation(
      id: 'inv1',
      weddingId: 'w1',
      ownerId: 'u1',
      code: 'GENERAL1',
      status: InvitationStatus.sent,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          invitationRepositoryProvider.overrideWithValue(
            _FakeInvitationRepository(invitation),
          ),
          currentWeddingProvider.overrideWith((ref) async => null),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: RsvpScreen(initialCode: 'GENERAL1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final nameField = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(nameField.enabled, isTrue);
  });

  test('invitation snapshot round-trips through toMap/fromMap', () {
    final invitation = Invitation(
      id: 'inv1',
      weddingId: 'w1',
      ownerId: 'u1',
      code: 'N53SDHCG',
      status: InvitationStatus.sent,
      brideName: 'Samrawit',
      groomName: 'Sebebe',
      weddingDate: DateTime.utc(2027, 4, 25),
      city: 'Addis Ababa',
      venueName: 'Grand Hall',
    );
    final restored = Invitation.fromMap('inv1', invitation.toMap());
    expect(restored.brideName, 'Samrawit');
    expect(restored.groomName, 'Sebebe');
    expect(restored.weddingDate, DateTime.utc(2027, 4, 25));
    expect(restored.city, 'Addis Ababa');
    expect(restored.venueName, 'Grand Hall');
  });
}
