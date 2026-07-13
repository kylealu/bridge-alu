import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums.dart';

class Startup {
  final String id;
  final String name;
  final String description;
  final String category;
  final String website;
  final String logoUrl;
  final String createdBy; // uid of the startup_admin who owns it
  final VerificationStatus status;

  const Startup({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.website = '',
    this.logoUrl = '',
    required this.createdBy,
    this.status = VerificationStatus.pending,
  });

  factory Startup.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Startup(
      id: d.id,
      name: m['name'] ?? '',
      description: m['description'] ?? '',
      category: m['category'] ?? '',
      website: m['website'] ?? '',
      logoUrl: m['logoUrl'] ?? '',
      createdBy: m['createdBy'] ?? '',
      status: VerificationStatusX.fromValue(m['verificationStatus']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'category': category,
        'website': website,
        'logoUrl': logoUrl,
        'createdBy': createdBy,
        'verificationStatus': status.value,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
