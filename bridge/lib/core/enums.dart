// All Firestore-stored enums live here so the string values used in the database
// are defined in exactly one place. Each enum has: value (what we write to
// Firestore), a fromValue factory (safe parse), and a human label for the UI.

enum UserRole { student, startupAdmin }

extension UserRoleX on UserRole {
  String get value => this == UserRole.student ? 'student' : 'startup_admin';
  String get label => this == UserRole.student ? 'Student' : 'Startup';
  static UserRole fromValue(String? v) =>
      v == 'startup_admin' ? UserRole.startupAdmin : UserRole.student;
}

enum LocationType { remote, onCampus, hybrid }

extension LocationTypeX on LocationType {
  String get value => name;
  String get label => switch (this) {
        LocationType.remote => 'Remote',
        LocationType.onCampus => 'On-campus',
        LocationType.hybrid => 'Hybrid',
      };
  static LocationType fromValue(String? v) => LocationType.values
      .firstWhere((e) => e.name == v, orElse: () => LocationType.onCampus);
}

enum CompensationType { unpaid, stipend, equity }

extension CompensationTypeX on CompensationType {
  String get value => name;
  String get label => switch (this) {
        CompensationType.unpaid => 'Unpaid experience',
        CompensationType.stipend => 'Stipend',
        CompensationType.equity => 'Equity',
      };
  static CompensationType fromValue(String? v) => CompensationType.values
      .firstWhere((e) => e.name == v, orElse: () => CompensationType.unpaid);
}

enum VerificationStatus { pending, verified, rejected }

extension VerificationStatusX on VerificationStatus {
  String get value => name;
  String get label => switch (this) {
        VerificationStatus.pending => 'Pending review',
        VerificationStatus.verified => 'Verified',
        VerificationStatus.rejected => 'Rejected',
      };
  static VerificationStatus fromValue(String? v) => VerificationStatus.values
      .firstWhere((e) => e.name == v, orElse: () => VerificationStatus.pending);
}

enum OpportunityStatus { open, closed }

extension OpportunityStatusX on OpportunityStatus {
  String get value => name;
  static OpportunityStatus fromValue(String? v) =>
      v == 'closed' ? OpportunityStatus.closed : OpportunityStatus.open;
}

enum ApplicationStatus { applied, underReview, accepted, rejected }

extension ApplicationStatusX on ApplicationStatus {
  String get value => name;
  String get label => switch (this) {
        ApplicationStatus.applied => 'Applied',
        ApplicationStatus.underReview => 'Under review',
        ApplicationStatus.accepted => 'Accepted',
        ApplicationStatus.rejected => 'Declined',
      };
  static ApplicationStatus fromValue(String? v) => ApplicationStatus.values
      .firstWhere((e) => e.name == v, orElse: () => ApplicationStatus.applied);
}
