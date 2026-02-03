class AppValidators {
  // Maximum lengths to prevent abuse
  static const int maxNameLength = 100;
  static const int maxEmailLength = 255;
  static const int maxPasswordLength = 128;
  static const int maxPhoneLength = 20;
  static const int maxTextLength = 1000;
  static const int maxCommentLength = 500;

  /// Sanitize input to prevent XSS attacks
  static String sanitizeInput(String? value) {
    if (value == null) return '';
    
    return value
        .trim()
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remove HTML tags
        .replaceAll(RegExp(r'[<>{}]'), ''); // Remove special characters
  }

  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (value.length > maxEmailLength) {
      return 'Email is too long';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    
    return null;
  }
  
  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (value.length > maxPasswordLength) {
      return 'Password is too long';
    }

    // Check for at least one uppercase, one lowercase, and one number
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    
    return null;
  }

  /// Lenient password validator for login (only checks if empty)
  static String? loginPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }
  
  static String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    if (value.length > maxTextLength) {
      return '$fieldName is too long';
    }

    return null;
  }
  
  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    if (value.length > maxPhoneLength) {
      return 'Phone number is too long';
    }
    
    // Remove all non-digit characters for validation
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Please enter a valid phone number';
    }
    
    return null;
  }
  
  static String? postalCodeValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Postal code is required';
    }
    
    // Canadian postal code validation (A1A 1A1 or A1A1A1)
    final postalCodeRegex = RegExp(r'^[A-Za-z]\d[A-Za-z]\s?\d[A-Za-z]\d$');
    
    if (!postalCodeRegex.hasMatch(value)) {
      return 'Please enter a valid postal code (e.g., K1A 0B1)';
    }
    
    return null;
  }

  /// Name validator (for user names, not technical fields)
  static String? nameValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    if (value.length > maxNameLength) {
      return 'Name is too long';
    }

    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }

    // Only allow letters, spaces, hyphens, and apostrophes
    if (!RegExp(r"^[a-zA-Z\s\-']+$").hasMatch(value)) {
      return 'Name can only contain letters, spaces, hyphens, and apostrophes';
    }

    return null;
  }

  /// Comment/review validator
  static String? commentValidator(String? value, {bool required = false}) {
    if (required && (value == null || value.trim().isEmpty)) {
      return 'Comment is required';
    }

    if (value != null && value.length > maxCommentLength) {
      return 'Comment is too long (max $maxCommentLength characters)';
    }

    return null;
  }

  /// Number validator (for quantities, ratings, etc.)
  static String? numberValidator(String? value, {
    int? min,
    int? max,
    bool required = true,
  }) {
    if (required && (value == null || value.isEmpty)) {
      return 'This field is required';
    }

    if (value != null && value.isNotEmpty) {
      final number = int.tryParse(value);
      if (number == null) {
        return 'Please enter a valid number';
      }

      if (min != null && number < min) {
        return 'Value must be at least $min';
      }

      if (max != null && number > max) {
        return 'Value must be at most $max';
      }
    }

    return null;
  }

  /// Rating validator (1-5 stars)
  static String? ratingValidator(int? value) {
    if (value == null || value < 1 || value > 5) {
      return 'Please select a rating between 1 and 5 stars';
    }
    return null;
  }

  /// Address validator
  static String? addressValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }

    if (value.length < 5) {
      return 'Address is too short';
    }

    if (value.length > maxTextLength) {
      return 'Address is too long';
    }

    return null;
  }

  /// City validator
  static String? cityValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'City is required';
    }

    if (value.length < 2) {
      return 'City name is too short';
    }

    if (value.length > 100) {
      return 'City name is too long';
    }

    // Only allow letters, spaces, and hyphens
    if (!RegExp(r'^[a-zA-Z\s\-]+$').hasMatch(value)) {
      return 'City name can only contain letters, spaces, and hyphens';
    }

    return null;
  }
}

