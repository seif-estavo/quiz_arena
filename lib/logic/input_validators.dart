class InputValidators {
  static final _nicknamePattern = RegExp(
    r'^[\p{L}\p{N}_]+( [\p{L}\p{N}_]+)*$',
    unicode: true,
  );

  static String? validateRequiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static String? validateQuestionOption(String? value, List<String> options) {
    final option = value?.trim().toLowerCase() ?? '';
    if (option.isEmpty) {
      return 'Option is required';
    }
    final matches = options.where(
      (answer) => answer.trim().toLowerCase() == option,
    );
    if (matches.length > 1) {
      return 'The four options must be different';
    }
    return null;
  }

  static String? validateCorrectOption(int? value) {
    if (value == null || value < 0 || value > 3) {
      return 'Choose one correct option';
    }
    return null;
  }

  static String? validatePlayerName(String? value, List<String> playerNames) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) {
      return 'Player name is required';
    }
    final matches = playerNames.where(
      (playerName) => playerName.trim().toLowerCase() == name,
    );
    if (matches.length > 1) {
      return 'Each player needs a different name';
    }
    return null;
  }

  static String? validateSelection(String? value) {
    if (value == null || value.isEmpty) {
      return 'Choose an option';
    }
    return null;
  }

  static String? validateQuestionCount(String? value) {
    final count = int.tryParse(value?.trim() ?? '');
    if (count == null || count < 5 || count > 50) {
      return 'Enter a whole number from 5 to 50';
    }
    return null;
  }

  static String? validateNickname(String? value) {
    // Matches the Firestore rules, which also keep nicknames unique.
    final nickname = value?.trim() ?? '';
    if (nickname.length < 3 || nickname.length > 15) {
      return 'Nickname must have 3–15 characters';
    }
    if (!_nicknamePattern.hasMatch(nickname)) {
      return 'Use letters, numbers, _ and single spaces';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must have at least 6 characters';
    }
    return null;
  }

  static String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
