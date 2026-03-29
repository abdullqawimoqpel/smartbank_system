class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegExp = RegExp(r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$');
    if (!emailRegExp.hasMatch(value)) return 'Enter a valid email address';
    return null;
  }

  static String? validatePassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minLength) return 'Password must be at least $minLength characters';
    if (!value.contains(RegExp(r'[A-Z]'))) return 'Password must contain at least one uppercase letter';
    if (!value.contains(RegExp(r'[0-9]'))) return 'Password must contain at least one number';
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return 'Password must contain at least one special character';
    return null;
  }

  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) return 'Username is required';
    if (value.length < 3) return 'Username must be at least 3 characters';
    if (value.length > 20) return 'Username must be less than 20 characters';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) return 'Username can only contain letters, numbers, and underscores';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final cleaned = value.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 9) return 'Phone number must be 9 digits';
    if (!cleaned.startsWith(RegExp(r'7[0-9]{8}'))) return 'Invalid Yemeni phone number';
    return null;
  }

  static String? validateAmount(String? value, {int? maxAmount}) {
    if (value == null || value.isEmpty) return 'Amount is required';
    final amount = double.tryParse(value);
    if (amount == null) return 'Enter a valid number';
    if (amount <= 0) return 'Amount must be greater than zero';
    if (maxAmount != null && amount > maxAmount) return 'Amount cannot exceed $maxAmount';
    return null;
  }

  static String? validateExpiryDate(String? value) {
    if (value == null || value.isEmpty) return 'Expiry date is required';
    final parts = value.split('/');
    if (parts.length != 2) return 'Use format MM/YY';
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);
    if (month == null || year == null) return 'Invalid date';
    if (month < 1 || month > 12) return 'Month must be between 1 and 12';
    final now = DateTime.now();
    final expiry = DateTime(2000 + year, month);
    if (expiry.isBefore(now)) return 'Card has expired';
    return null;
  }

  static String? validateCVV(String? value) {
    if (value == null || value.isEmpty) return 'CVV is required';
    if (!RegExp(r'^[0-9]{3,4}$').hasMatch(value)) return 'CVV must be 3 or 4 digits';
    return null;
  }

  static String? validatePasswordMatch(String? value, String? other) {
    if (value != other) return 'Passwords do not match';
    return null;
  }
}
