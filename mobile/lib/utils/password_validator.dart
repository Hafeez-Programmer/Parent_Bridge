/// Individual password rule check result.
class PasswordCheck {
  const PasswordCheck({
    required this.id,
    required this.label,
    required this.met,
  });

  final String id;
  final String label;
  final bool met;
}

/// Aggregated password validation result.
class PasswordValidationResult {
  const PasswordValidationResult({
    required this.valid,
    required this.checks,
    required this.firstError,
  });

  final bool valid;
  final List<PasswordCheck> checks;
  final String? firstError;
}

/// Validates a password against ParentBridge security rules:
/// - 6 to 15 characters
/// - At least 1 uppercase letter (A-Z)
/// - At least 1 lowercase letter (a-z)
/// - At least 1 numeric digit (0-9)
/// - At least 1 special character
PasswordValidationResult validatePassword(String password) {
  final checks = <PasswordCheck>[
    PasswordCheck(
      id: 'length',
      label: '6–15 characters',
      met: password.length >= 6 && password.length <= 15,
    ),
    PasswordCheck(
      id: 'upper',
      label: 'At least 1 uppercase letter (A-Z)',
      met: RegExp(r'[A-Z]').hasMatch(password),
    ),
    PasswordCheck(
      id: 'lower',
      label: 'At least 1 lowercase letter (a-z)',
      met: RegExp(r'[a-z]').hasMatch(password),
    ),
    PasswordCheck(
      id: 'number',
      label: 'At least 1 number (0-9)',
      met: RegExp(r'[0-9]').hasMatch(password),
    ),
    PasswordCheck(
      id: 'special',
      label: 'At least 1 special character (!@#\$...)',
      met: RegExp(r'[^A-Za-z0-9]').hasMatch(password),
    ),
  ];

  final unmet = checks.where((c) => !c.met).toList();
  return PasswordValidationResult(
    valid: unmet.isEmpty,
    checks: checks,
    firstError: unmet.isNotEmpty
        ? 'Password must include: ${unmet.map((u) => u.label).join(', ')}.'
        : null,
  );
}

/// Form field validator wrapper for [validatePassword].
String? validatePasswordFormField(String? value) {
  if (value == null || value.isEmpty) {
    return 'Enter your password';
  }
  return validatePassword(value).firstError;
}
