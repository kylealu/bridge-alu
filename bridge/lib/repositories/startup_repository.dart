import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums.dart';
import '../models/startup.dart';

abstract class StartupRepository {
  Stream<Startup?> myStartup(String uid);
  Stream<Startup?> watchById(String id);
  Future<void> createStartup(Startup s);
  Stream<bool> isAdmin(String uid); // admins/{uid} exists
  Stream<List<Startup>> pendingStartups(); // admin review queue
  Future<void> setStatus(String startupId, VerificationStatus status);
}

class FirebaseStartupRepository implements StartupRepository {
  final FirebaseFirestore _db;
  FirebaseStartupRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _c => _db.collection('startups');

  @override
  Stream<Startup?> myStartup(String uid) => _c
      .where('createdBy', isEqualTo: uid)
      .limit(1)
      .snapshots()
      .map((s) => s.docs.isEmpty ? null : Startup.fromDoc(s.docs.first));

  @override
  Stream<Startup?> watchById(String id) =>
      _c.doc(id).snapshots().map((d) => d.exists ? Startup.fromDoc(d) : null);

  @override
  Future<void> createStartup(Startup s) => _c.add(s.toMap());

  // An admin is simply a uid with a doc in the `admins` collection. You add
  // yourself in the Firebase console during the demo to reveal the review panel.
  @override
  Stream<bool> isAdmin(String uid) =>
      _db.collection('admins').doc(uid).snapshots().map((d) => d.exists);

  @override
  Stream<List<Startup>> pendingStartups() => _c
      .where('verificationStatus', isEqualTo: 'pending')
      .snapshots()
      .map((s) => s.docs.map(Startup.fromDoc).toList());

  @override
  Future<void> setStatus(String startupId, VerificationStatus status) =>
      _c.doc(startupId).update({'verificationStatus': status.value});
}
