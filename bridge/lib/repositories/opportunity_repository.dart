import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/opportunity.dart';

abstract class OpportunityRepository {
  Stream<List<Opportunity>> openOpportunities();
  Stream<List<Opportunity>> byStartup(String startupId);
  Future<void> create(Opportunity o);
  Future<void> update(String id, Map<String, dynamic> data);
  Future<void> close(String id);
  Future<void> delete(String id);
}

class FirebaseOpportunityRepository implements OpportunityRepository {
  final FirebaseFirestore _db;
  FirebaseOpportunityRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _c => _db.collection('opportunities');

  // NOTE (scalability trade-off, say this in the demo): we filter only by
  // status server-side (a single-field query, so no composite index needed).
  // Category / skill / search are applied client-side in DiscoveryCubit. Fine
  // for a class-sized dataset; at scale you'd move these to indexed queries.
  @override
  Stream<List<Opportunity>> openOpportunities() => _c
      .where('status', isEqualTo: 'open')
      .snapshots()
      .map((s) => s.docs.map(Opportunity.fromDoc).toList());

  @override
  Stream<List<Opportunity>> byStartup(String startupId) => _c
      .where('startupId', isEqualTo: startupId)
      .snapshots()
      .map((s) => s.docs.map(Opportunity.fromDoc).toList());

  @override
  Future<void> create(Opportunity o) => _c.add(o.toMap());

  @override
  Future<void> update(String id, Map<String, dynamic> data) => _c.doc(id).update(data);

  @override
  Future<void> close(String id) => _c.doc(id).update({'status': 'closed'});

  // Hard delete: removes the opportunity document entirely (the D in CRUD).
  @override
  Future<void> delete(String id) => _c.doc(id).delete();
}
