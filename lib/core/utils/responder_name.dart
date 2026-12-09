/// Name-based dedup for general-invitation answers.
///
/// A general link has no sign-in, so the typed name is the only identity.
/// Two answers count as the same person when their names match after
/// trimming, collapsing inner whitespace, and lowercasing — so "Almaz",
/// " almaz " and "ALMAZ" are one person, and a second answer updates the
/// first instead of adding a duplicate row.
///
/// The slug is used as (part of) a Firestore document ID, so the second
/// write lands on the same document. It keeps Unicode letters (Amharic
/// names stay readable in the ID) and replaces everything else with '-'.
String normalizeResponderName(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

String responderSlug(String name) {
  final slug = normalizeResponderName(name)
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'unnamed' : slug;
}

/// Document ID for one name's answer under
/// `invitations/{invitationId}/responses`.
String rsvpResponseDocId(String responderName) =>
    'r-${responderSlug(responderName)}';

/// Document ID for one name's guest row under
/// `weddings/{weddingId}/guests`. The `general-` prefix keeps these rows
/// apart from the auto-generated IDs of manually added guests.
String generalGuestDocId(String responderName) =>
    'general-${responderSlug(responderName)}';
