import 'package:intl/intl.dart';

/// Helper functions for the app
class Helpers {
  /// Format a date as a relative time (e.g., "2 hours ago")
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(dateTime);
    }
  }

  /// Format a date as a full date string
  static String formatFullDate(DateTime dateTime) {
    return DateFormat('MMMM d, y').format(dateTime);
  }

  /// Format a date with time
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d, y h:mm a').format(dateTime);
  }

  /// Format points with proper pluralization
  static String formatPoints(int points) {
    return '$points ${points == 1 ? 'point' : 'points'}';
  }

  /// Validate PIN
  static bool isValidPin(String pin) {
    if (pin.length != 4) return false;
    return int.tryParse(pin) != null;
  }

  /// Validate email
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Show a snackbar
  static void showSnackBar({
    required context,
    required String message,
    bool isError = false,
  }) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: isError ? const Color(0xFFEF4444) : null,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
