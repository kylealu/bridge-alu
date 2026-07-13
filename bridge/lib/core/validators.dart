// Bridge is ALU-only, so every account must use an ALU email: student
// (@alustudent.com) or staff/startup (@alueducation.com). Enforced in the
// signup form, the login form, the Google flow, and the Firestore rules.
class AppValidators {
  static const allowedDomains = ['alustudent.com', 'alueducation.com'];

  static bool isAluEmail(String? email) {
    final value = (email ?? '').trim().toLowerCase();
    return allowedDomains.any((d) => value.endsWith('@$d'));
  }

  // Form validator: returns null when valid, or an error message to show.
  static String? email(String? v) {
    final value = (v ?? '').trim().toLowerCase();
    if (value.isEmpty || !value.contains('@')) return 'Enter a valid email';
    if (!isAluEmail(value)) {
      return 'Use your ALU email (@alustudent.com or @alueducation.com)';
    }
    return null;
  }

  static String? password(String? v) =>
      (v == null || v.length < 6) ? 'At least 6 characters' : null;
}
