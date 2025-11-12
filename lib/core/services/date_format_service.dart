class DateFormatService {
  static String formatRelativeDate(dynamic dateInput) {
    DateTime date;
    try {
      if (dateInput is String) {
        date = _parseDateString(dateInput);
      } else if (dateInput is DateTime) {
        date = dateInput;
      } else {
        throw ArgumentError('Input must be a DateTime or a valid date string');
      }
    } catch (e) {
      return 'Invalid date';
    }

    final now = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    ); // IST is UTC+5:30
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'just now';
    }
  }

  static DateTime _parseDateString(String dateStr) {
    try {
      // Trim whitespace and handle formats like '2025-3-1' or '2025-3-1 14:30'
      final trimmedStr = dateStr.trim();
      final parts = trimmedStr.split(' ');
      final datePart = parts[0].split('-');
      if (datePart.length != 3) throw FormatException('Invalid date format');

      int year = int.parse(datePart[0]);
      int month = int.parse(datePart[1]);
      int day = int.parse(datePart[2]);

      // Validate date components
      if (month < 1 || month > 12 || day < 1 || day > 31) {
        throw FormatException('Invalid month or day');
      }

      // Handle time if provided (e.g., '14:30')
      int hour = 0;
      int minute = 0;
      if (parts.length > 1) {
        final timePart = parts[1].split(':');
        if (timePart.length != 2) throw FormatException('Invalid time format');
        hour = int.parse(timePart[0]);
        minute = int.parse(timePart[1]);
        if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
          throw FormatException('Invalid hour or minute');
        }
      }

      return DateTime.utc(
        year,
        month,
        day,
        hour,
        minute,
      ).add(const Duration(hours: 5, minutes: 30)); // Convert to IST
    } catch (e) {
      throw FormatException(
        'Invalid date string format. Expected: YYYY-M-D [HH:MM], got: $dateStr',
      );
    }
  }
}
