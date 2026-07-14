import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums.dart';
import '../models/application.dart';

abstract class ApplicationRepository {
  Future<bool> hasApplied(String opportunityId, String studentUid);
  Future<void> apply(Application a);
  Stream<List<Application>> myApplications(String studentUid);
  Stream<List<Application>> forOpportunity(String opportunityId);
  Future<void> setStatus(String applicationId, ApplicationStatus status);
}

class FirebaseApplicationRepository implements ApplicationRepository {
  final FirebaseFirestore _db;
  FirebaseApplicationRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _c => _db.collection('applications');

  // Deterministic id = one application per student per opportunity, enforced by
  // the database itself rather than by app logic.
  String _id(String opp, String uid) => '${opp}_$uid';

  @override
  Future<bool> hasApplied(String opportunityId, String studentUid) async {
    try {
      return (await _c.doc(_id(opportunityId, studentUid)).get()).exists;
    } catch (_) {
      // Under strict security rules, a read of a not-yet-created application can
      // be denied. Treat that as "not applied" so the Apply button still shows.
      return false;
    }
  }

  @override
  Future<void> apply(Application a) => _c.doc(_id(a.opportunityId, a.studentUid)).set(a.toMap());

  @override
  Stream<List<Application>> myApplications(String studentUid) => _c
      .where('studentUid', isEqualTo: studentUid)
      .snapshots()
      .map((s) => s.docs.map(Application.fromDoc).toList());

  @override
  Stream<List<Application>> forOpportunity(String opportunityId) => _c
      .where('opportunityId', isEqualTo: opportunityId)
      .snapshots()
      .map((s) => s.docs.map(Application.fromDoc).toList());

  @override
  Future<void> setStatus(String applicationId, ApplicationStatus status) =>
      _c.doc(applicationId).update({'status': status.value});
}
