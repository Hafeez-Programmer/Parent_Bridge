export interface PasswordCheck {
  id: string;
  label: string;
  met: boolean;
}

export interface PasswordValidationResult {
  valid: boolean;
  checks: PasswordCheck[];
  firstError: string | null;
}

export function validatePassword(password: string): PasswordValidationResult {
  const checks: PasswordCheck[] = [
    {
      id: 'length',
      label: '6–15 characters',
      met: password.length >= 6 && password.length <= 15,
    },
    {
      id: 'upper',
      label: 'At least 1 uppercase letter (A-Z)',
      met: /[A-Z]/.test(password),
    },
    {
      id: 'lower',
      label: 'At least 1 lowercase letter (a-z)',
      met: /[a-z]/.test(password),
    },
    {
      id: 'number',
      label: 'At least 1 number (0-9)',
      met: /[0-9]/.test(password),
    },
    {
      id: 'special',
      label: 'At least 1 special character (!@#$...)',
      met: /[^A-Za-z0-9]/.test(password),
    },
  ];

  const unmet = checks.filter((c) => !c.met);
  return {
    valid: unmet.length === 0,
    checks,
    firstError:
      unmet.length > 0
        ? `Password must meet all requirements: ${unmet.map((u) => u.label).join(', ')}.`
        : null,
  };
}
