import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums.dart';

class Opportunity {
  final String id;
  final String startupId;
  final String startupName; // denormalized so list cards render in one read
  final String startupLogoUrl;
  final String title;
  final String description;
  final String category;
  final List<String> skillsRequired;
  final int commitmentHrsPerWeek;
  final LocationType locationType;
  final CompensationType compensationType;
  final OpportunityStatus status;
  final DateTime? postedAt;

  const Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    this.startupLogoUrl = '',
    required this.title,
    required this.description,
    required this.category,
    this.skillsRequired = const [],
    this.commitmentHrsPerWeek = 0,
    this.locationType = LocationType.onCampus,
    this.compensationType = CompensationType.unpaid,
    this.status = OpportunityStatus.open,
    this.postedAt,
  });

  factory Opportunity.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Opportunity(
      id: d.id,
      startupId: m['startupId'] ?? '',
      startupName: m['startupName'] ?? '',
      startupLogoUrl: m['startupLogoUrl'] ?? '',
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      category: m['category'] ?? '',
      skillsRequired: List<String>.from(m['skillsRequired'] ?? const []),
      commitmentHrsPerWeek: (m['commitmentHrsPerWeek'] as num?)?.toInt() ?? 0,
      locationType: LocationTypeX.fromValue(m['locationType']),
      compensationType: CompensationTypeX.fromValue(m['compensationType']),
      status: OpportunityStatusX.fromValue(m['status']),
      postedAt: (m['postedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'startupId': startupId,
        'startupName': startupName,
        'startupLogoUrl': startupLogoUrl,
        'title': title,
        'description': description,
        'category': category,
        'skillsRequired': skillsRequired,
        'commitmentHrsPerWeek': commitmentHrsPerWeek,
        'locationType': locationType.value,
        'compensationType': compensationType.value,
        'status': status.value,
        'postedAt': FieldValue.serverTimestamp(),
      };
}
