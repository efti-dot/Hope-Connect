import 'package:flutter/material.dart';

class Validator {
  /// Validate email address
  static FormFieldValidator<String> email() {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return "Email is required";
      }
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value.trim())) {
        return "Enter a valid email address";
      }
      return null;
    };
  }

  /// Validate password
  static FormFieldValidator<String> password({int minLength = 6}) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return "Password is required";
      }
      if (value.length < minLength) {
        return "Password must be at least $minLength characters";
      }

      // Simplified password regex: At least one lowercase, one uppercase, and one special character
      final strongRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*[!@#$%^&*(),.?":{}|<>]).{6,}$');
      if (!strongRegex.hasMatch(value)) {
        return "Password must contain at least one uppercase letter, one lowercase letter, and one special character";
      }

      return null;
    };
  }


  /// Confirm password (match check)
  static FormFieldValidator<String> confirmPassword(String? originalPassword) {

    return (String? value) {
      print('valeu: $value, original: $originalPassword');
      if (value == null || value.isEmpty) {
        return "Confirm Password is required";
      }
      if (value != originalPassword) {
        return "Passwords do not match";
      }
      return null;
    };
  }

  /// Validate name
  static FormFieldValidator<String> name({String fieldName = "Name"}) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return "$fieldName is required";
      }
      if (value.length < 3) {
        return "$fieldName must be at least 3 characters";
      }
      // Optional: Validate special characters like hyphen or apostrophe
      /*final nameRegex = RegExp(r'^[a-zA-Z\s\-\'\.]+$');
      if (!nameRegex.hasMatch(value.trim())) {
      return "$fieldName can only contain letters, spaces, hyphens, and apostrophes.";
      }*/
      return null;
    };
  }

  /// Validate username
  static FormFieldValidator<String> username() {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return "Username is required";
      }
      if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
        return "Only letters, numbers, and underscores allowed";
      }
      return null;
    };
  }

  /// Validate phone number
  static FormFieldValidator<String> phone() {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return "Phone number is required";
      }
      if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value)) {
        return "Enter a valid phone number";
      }
      return null;
    };
  }

  /// Validate generic required field
  static FormFieldValidator<String> required({String fieldName = "This field"}) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return "$fieldName is required";
      }
      return null;
    };
  }

  /// Validate numeric field
  static FormFieldValidator<String> number({String fieldName = "This field"}) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return "$fieldName is required";
      }
      if (double.tryParse(value) == null) {
        return "$fieldName must be a number";
      }
      return null;
    };
  }

  /// Validate age (min, max)
  static FormFieldValidator<String> age({int min = 18, int max = 100}) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return "Age is required";
      }
      final age = int.tryParse(value);
      if (age == null) {
        return "Age must be a valid number";
      }
      if (age < min || age > max) {
        return "Age must be between $min and $max";
      }
      return null;
    };
  }

  /// Validate URL
  static FormFieldValidator<String> url() {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return "URL is required";
      }
      final uri = Uri.tryParse(value);
      if (uri == null || (!uri.isAbsolute)) {
        return "Enter a valid URL";
      }
      return null;
    };
  }

  /// Validate credit card number (basic check)
  static FormFieldValidator<String> creditCard() {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return "Card number is required";
      }
      // Allow spaces and dashes
      if (!RegExp(r'^[0-9]{13,19}$').hasMatch(value.replaceAll(RegExp(r'[^0-9]'), ''))) {
        return "Enter a valid card number (13 to 19 digits)";
      }
      return null;
    };
  }
}
