class Validators {
  Validators._();

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    final error = required(value, fieldName: 'Email');
    if (error != null) return error;

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    final error = required(value, fieldName: 'Password');
    if (error != null) return error;

    if (value!.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? phone(String? value) {
    final error = required(value, fieldName: 'Phone');
    if (error != null) return error;

    final normalized = value!.replaceAll(RegExp(r'[\s-]'), '');
    final isLocalSriLankan = RegExp(r'^0[1-9]\d{8}$').hasMatch(normalized);
    final isInternational = RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(normalized);

    if (!isLocalSriLankan && !isInternational) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String normalizePhoneForApi(String value) {
    final normalized = value.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (RegExp(r'^0[1-9]\d{8}$').hasMatch(normalized)) {
      return '+94${normalized.substring(1)}';
    }
    return normalized;
  }

  static String? confirmPassword(String? value, String? password) {
    final error = required(value, fieldName: 'Confirm password');
    if (error != null) return error;

    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
