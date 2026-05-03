class Validators {
  /// Validate email format
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  /// Validate password
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  /// Validate confirm password
  static String? validateConfirmPassword(String? password, String? confirmPassword) {
    final passwordError = validatePassword(confirmPassword);
    if (passwordError != null) {
      return passwordError;
    }

    if (password != confirmPassword) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Validate full name
  static String? validateFullName(String? fullName) {
    if (fullName == null || fullName.isEmpty) {
      return 'Full name is required';
    }

    if (fullName.length < 2) {
      return 'Full name must be at least 2 characters';
    }

    return null;
  }

  /// Validate phone number
  static String? validatePhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      return null; // Phone number is optional
    }

    final phoneRegex = RegExp(r'^[0-9]{10,}$');

    if (!phoneRegex.hasMatch(phoneNumber)) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  /// Validate event name
  static String? validateEventName(String? eventName) {
    if (eventName == null || eventName.isEmpty) {
      return 'Event name is required';
    }

    if (eventName.length < 2) {
      return 'Event name must be at least 2 characters';
    }

    return null;
  }

  /// Validate budget
  static String? validateBudget(String? budget) {
    if (budget == null || budget.isEmpty) {
      return null; // Budget is optional
    }

    try {
      double.parse(budget);
      return null;
    } catch (e) {
      return 'Please enter a valid budget amount';
    }
  }

  /// Validate estimated guests
  static String? validateEstimatedGuests(String? guests) {
    if (guests == null || guests.isEmpty) {
      return null; // Guests is optional
    }

    try {
      final num = int.parse(guests);
      if (num < 0) {
        return 'Number of guests must be positive';
      }
      return null;
    } catch (e) {
      return 'Please enter a valid number';
    }
  }
}
