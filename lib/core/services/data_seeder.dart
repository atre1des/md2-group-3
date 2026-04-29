import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/constants/seed_data.dart';

/// Seeds the Firestore `teachers` collection with the curated professor list
/// on the very first app launch. Subsequent launches skip this instantly.
///
/// Sentinel document: `_meta/professors_seeded_v2`
///   v1 → seeded under 'Astana IT University' (wrong)
///   v2 → corrected to 'Maqsut Narikbayev University'
///
/// Individual professor documents use a deterministic ID derived from the
/// professor's name, so batch.set overwrites any previously seeded doc safely.
Future<void> seedProfessors(FirebaseFirestore firestore) async {
  try {
    final metaRef = firestore.collection('_meta').doc('professors_seeded_v2');
    final metaDoc = await metaRef.get();
    if (metaDoc.exists) return; // already seeded with correct university

    final batch = firestore.batch();
    final teachers = firestore.collection(FirestoreCollections.teachers);
    final now = Timestamp.now();

    for (final prof in kSeedProfessors) {
      // Deterministic doc ID → safe to run multiple times
      final docId = prof.name.toLowerCase().replaceAll(RegExp(r'\s+'), '_');
      final ref = teachers.doc(docId);
      batch.set(ref, {
        'name': prof.name,
        'universityName': kSeedUniversity,
        'department': prof.department,
        'courses': prof.courses,
        'createdByUid': 'system',
        'averageRating': 0.0,
        'reviewCount': 0,
        'photoUrl': null,
        'createdAt': now,
      });
    }

    // Mark seeding done (written last so a crash mid-batch retries cleanly)
    batch.set(metaRef, {'seededAt': now});
    await batch.commit();
  } catch (e) {
    // Non-fatal — app works fine even if seeding fails (e.g. offline)
    // ignore: avoid_print
    print('[DataSeeder] professor seeding skipped: $e');
  }
}
