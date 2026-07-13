import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums.dart';

class Application {
  final String id;
  final String opportunityId;
  final String opportunityTitle; // denormalized for both list views
  final String startupName;
  final String studentUid;
  final String studentName;
  final String studentPhotoUrl;
  final ApplicationStatus status;
  final String note;
  final DateTime? appliedAt;

  const Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupName,
    required this.studentUid,
    required this.studentName,
    this.studentPhotoUrl = '',
    this.status = ApplicationStatus.applied,
    this.note = '',
    this.appliedAt,
  });

  factory Application.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Application(
      id: d.id,
      opportunityId: m['opportunityId'] ?? '',
      opportunityTitle: m['opportunityTitle'] ?? '',
      startupName: m['startupName'] ?? '',
      studentUid: m['studentUid'] ?? '',
      studentName: m['studentName'] ?? '',
      studentPhotoUrl: m['studentPhotoUrl'] ?? '',
      status: ApplicationStatusX.fromValue(m['status']),
      note: m['note'] ?? '',
      appliedAt: (m['appliedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'opportunityId': opportunityId,
        'opportunityTitle': opportunityTitle,
        'startupName': startupName,
        'studentUid': studentUid,
        'studentName': studentName,
        'studentPhotoUrl': studentPhotoUrl,
        'status': status.value,
        'note': note,
        'appliedAt': FieldValue.serverTimestamp(),
      };
}
