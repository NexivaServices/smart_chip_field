/// Pre-built validators for common use cases
class ChipValidators {
  /// Validates email addresses
  /// Returns null if valid, error message if invalid
  static String? email(String value) {
    if (value.isEmpty) {
      return 'Email cannot be empty';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9][a-zA-Z0-9._%+-]*@[a-zA-Z0-9][a-zA-Z0-9.-]*\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Invalid email format';
    }

    if (value.contains('..')) {
      return 'Email cannot contain consecutive dots';
    }

    return null;
  }

  /// Validates that input contains no spaces
  static String? noSpaces(String value) {
    if (value.contains(' ')) {
      return 'Cannot contain spaces';
    }
    return null;
  }

  /// Validates minimum length
  static String? Function(String) minLength(int length) {
    return (String value) {
      if (value.length < length) {
        return 'Must be at least $length characters';
      }
      return null;
    };
  }

  /// Validates maximum length
  static String? Function(String) maxLength(int length) {
    return (String value) {
      if (value.length > length) {
        return 'Must be at most $length characters';
      }
      return null;
    };
  }

  /// Combines multiple validators
  static String? Function(String) combine(List<String? Function(String)> validators) {
    return (String value) {
      for (var validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
