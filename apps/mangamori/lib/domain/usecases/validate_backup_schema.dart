import 'dart:convert';

class ValidationResult {
  final bool isValid;
  final String? error;
  final int schemaVersion;
  final int engineProtocolVersion;

  const ValidationResult({
    required this.isValid,
    this.error,
    this.schemaVersion = 0,
    this.engineProtocolVersion = 0,
  });
}

class ValidateBackupSchema {
  const ValidateBackupSchema();

  ValidationResult execute(String rawJson) {
    try {
      final Map<String, dynamic> map = jsonDecode(rawJson) as Map<String, dynamic>;

      final schemaVersion = map['schemaVersion'] as int?;
      if (schemaVersion == null || schemaVersion != 1) {
        return ValidationResult(
          isValid: false,
          error: 'Unsupported backup schema version: $schemaVersion (expected 1)',
        );
      }

      final engineProtocolVersion = map['engineProtocolVersion'] as int? ?? 1;
      final data = map['data'] as Map<String, dynamic>?;
      if (data == null) {
        return ValidationResult(
          isValid: false,
          error: 'Missing data payload in backup JSON',
        );
      }

      final items = data['readingItems'] as List?;
      final sessions = data['readingSessions'] as List?;
      final bookmarks = data['bookmarks'] as List?;

      if (items == null || sessions == null || bookmarks == null) {
        return ValidationResult(
          isValid: false,
          error: 'Incomplete backup data structure (items, sessions, or bookmarks missing)',
        );
      }

      return ValidationResult(
        isValid: true,
        schemaVersion: schemaVersion,
        engineProtocolVersion: engineProtocolVersion,
      );
    } catch (e) {
      return ValidationResult(
        isValid: false,
        error: 'Invalid JSON backup format: $e',
      );
    }
  }
}
