class InputValidator {
  static bool isValidText(String? text) {
    if (text == null || text.isEmpty) {
      return false;
    }

    // Remove whitespace and check if the text is still not empty
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      return false;
    }

    // Check for minimum length (e.g., at least 2 characters)
    if (trimmedText.length < 2) {
      return false;
    }

    // Check if the text contains at least one word character
    final hasWordChar = RegExp(r'\w').hasMatch(trimmedText);
    if (!hasWordChar) {
      return false;
    }

    return true;
  }
}