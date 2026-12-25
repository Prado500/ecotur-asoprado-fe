/// One requirement of a new password: what it asks for and how to check it.
///
/// The sign-up shows the list while the user types, and the validator of the
/// password uses the same list, so the two can never disagree.
class PasswordRule {
  /// What the rule asks for, as the user reads it.
  final String label;

  /// Whether [password] meets the rule.
  final bool Function(String password) isMet;

  /// Creates a rule from its [label] and its check.
  const PasswordRule(this.label, this.isMet);
}

/// The rules of the sign-in and sign-up inputs, written once.
///
/// Each method returns the message to show under the input, or null when the
/// value is valid. They mirror what the API accepts, so a value that passes
/// here is not rejected there for its format.
class Validators {
  Validators._();

  /// Longest first name or last name the API accepts.
  static const int nameMaxLength = 65;

  /// Most digits a citizenship card number has.
  static const int cedulaMaxLength = 10;

  /// Digits of a Colombian mobile number.
  static const int phoneLength = 10;

  static const int _nameMinLength = 2;
  static const int _passwordMinLength = 8;

  static final _nameRegex = RegExp(
    r'^[A-Za-zÁÉÍÓÚáéíóúÜüÑñ]+(?:\s[A-Za-zÁÉÍÓÚáéíóúÜüÑñ]+)*$',
  );
  static final _cedulaRegex = RegExp(r'^\d{6,10}$');
  static final _phoneRegex = RegExp(r'^3\d{9}$');
  static final _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final _upperCaseRegex = RegExp(r'[A-Z]');
  static final _lowerCaseRegex = RegExp(r'[a-z]');
  static final _digitRegex = RegExp(r'[0-9]');

  /// What a new password must have, in the order the sign-up lists it.
  static const List<PasswordRule> passwordRules = [
    PasswordRule('8 caracteres o más', _hasMinLength),
    PasswordRule('Una mayúscula', _hasUpperCase),
    PasswordRule('Una minúscula', _hasLowerCase),
    PasswordRule('Un número', _hasDigit),
  ];

  /// First names: letters only, one space between words.
  static String? firstName(String? value) =>
      _name(value, emptyMessage: 'Escribe tus nombres.');

  /// Last names: the same rule as [firstName].
  static String? lastName(String? value) =>
      _name(value, emptyMessage: 'Escribe tus apellidos.');

  /// Citizenship card number: 6 to 10 digits.
  static String? cedula(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Escribe tu número de cédula.';
    if (!_cedulaRegex.hasMatch(text)) {
      return 'La cédula tiene entre 6 y 10 dígitos, sin puntos.';
    }
    return null;
  }

  /// Mobile number. The API does not require it, so an empty value is valid;
  /// a value that is given must be a Colombian mobile.
  static String? optionalPhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!_phoneRegex.hasMatch(text)) {
      return 'Escribe un celular de 10 dígitos que empiece por 3.';
    }
    return null;
  }

  /// Email address.
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Escribe tu correo electrónico.';
    if (!_emailRegex.hasMatch(text)) {
      return 'Este correo no parece válido. Revísalo.';
    }
    return null;
  }

  /// Password of an existing account: the sign-in only asks that it is there,
  /// because the rules of a new password may be newer than the account.
  static String? currentPassword(String? value) {
    if (value == null || value.isEmpty) return 'Escribe tu contraseña.';
    return null;
  }

  /// New password: it must meet every one of the [passwordRules].
  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.trim().isEmpty) return 'Crea una contraseña.';
    if (passwordRules.any((rule) => !rule.isMet(text))) {
      return 'A tu contraseña le falta cumplir los requisitos.';
    }
    return null;
  }

  /// Second typing of a new password: it must be the same as [password].
  static String? passwordConfirmation(String? value, String password) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Escribe otra vez tu contraseña.';
    if (text != password.trim()) return 'Las contraseñas no coinciden.';
    return null;
  }

  static String? _name(String? value, {required String emptyMessage}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return emptyMessage;
    if (text.length < _nameMinLength) return 'Escribe al menos 2 letras.';
    if (text.length > nameMaxLength) return 'Usa 65 letras como máximo.';
    if (!_nameRegex.hasMatch(text)) {
      return 'Usa solo letras, con un espacio entre palabras.';
    }
    return null;
  }

  // The rules look at the password without the spaces around it, because that
  // is the value the sign-up sends and the sign-in compares.
  static bool _hasMinLength(String password) =>
      password.trim().length >= _passwordMinLength;

  static bool _hasUpperCase(String password) =>
      _upperCaseRegex.hasMatch(password);

  static bool _hasLowerCase(String password) =>
      _lowerCaseRegex.hasMatch(password);

  static bool _hasDigit(String password) => _digitRegex.hasMatch(password);
}
