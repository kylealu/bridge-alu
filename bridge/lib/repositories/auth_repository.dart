import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/enums.dart';
import '../core/validators.dart';
import '../models/app_user.dart';

// Interface first. The UI and cubits only ever depend on THIS type, never on
// FirebaseAuth or Firestore directly. That boundary is the main thing to defend
// in the demo: swap this implementation for a fake and the app still runs.
abstract class AuthRepository {
  Stream<User?> authState();
  Stream<AppUser?> appUserStream(String uid);
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });
  Future<void> signIn({required String email, required String password});
  Future<void> signInWithGoogle(UserRole roleIfNew);
  Future<void> signOut();
  Future<void> updateProfile(AppUser user);
}

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  @override
  Stream<User?> authState() => _auth.authStateChanges();

  @override
  Stream<AppUser?> appUserStream(String uid) =>
      _users.doc(uid).snapshots().map((d) => d.exists ? AppUser.fromDoc(d) : null);

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    // 1) create the auth account, 2) write the matching profile doc. The doc id
    // equals the auth uid so a user and their profile are always the same key.
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = AppUser(uid: cred.user!.uid, name: name.trim(), email: email.trim(), role: role);
    await _users.doc(cred.user!.uid).set(user.toMap());
  }

  @override
  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  @override
  Future<void> signInWithGoogle(UserRole roleIfNew) async {
    final gUser = await GoogleSignIn().signIn();
    if (gUser == null) return; // user cancelled the Google sheet
    // ALU-only: reject any Google account that is not an ALU student email
    // before it ever reaches Firebase Auth.
    if (!AppValidators.isAluEmail(gUser.email)) {
      await GoogleSignIn().signOut();
      throw Exception('alu-domain-only');
    }
    final gAuth = await gUser.authentication;
    final cred = GoogleAuthProvider.credential(
      accessToken: gAuth.accessToken,
      idToken: gAuth.idToken,
    );
    final res = await _auth.signInWithCredential(cred);
    // First Google sign-in: create a profile doc with the chosen role.
    final ref = _users.doc(res.user!.uid);
    if (!(await ref.get()).exists) {
      await ref.set(AppUser(
        uid: res.user!.uid,
        name: res.user!.displayName ?? 'Student',
        email: res.user!.email ?? '',
        role: roleIfNew,
      ).toMap());
    }
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  @override
  Future<void> updateProfile(AppUser user) => _users.doc(user.uid).set({
        'name': user.name,
        'bio': user.bio,
        'skills': user.skills,
        'links': user.links,
        'photoUrl': user.photoUrl,
      }, SetOptions(merge: true));
}
