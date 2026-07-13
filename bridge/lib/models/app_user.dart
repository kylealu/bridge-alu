import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String bio;
  final List<String> skills;
  final Map<String, String> links;
  final String photoUrl;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.bio = '',
    this.skills = const [],
    this.links = const {},
    this.photoUrl = '',
  });

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return AppUser(
      uid: d.id,
      name: m['name'] ?? '',
      email: m['email'] ?? '',
      role: UserRoleX.fromValue(m['role']),
      bio: m['bio'] ?? '',
      skills: List<String>.from(m['skills'] ?? const []),
      links: Map<String, String>.from(m['links'] ?? const {}),
      photoUrl: m['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role.value,
        'bio': bio,
        'skills': skills,
        'links': links,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };

  AppUser copyWith({
    String? name,
    String? bio,
    List<String>? skills,
    Map<String, String>? links,
    String? photoUrl,
  }) =>
      AppUser(
        uid: uid,
        name: name ?? this.name,
        email: email,
        role: role,
        bio: bio ?? this.bio,
        skills: skills ?? this.skills,
        links: links ?? this.links,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}
