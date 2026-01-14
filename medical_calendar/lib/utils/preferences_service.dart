import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class PreferencesService {
  static const String _calendarFormatKey = 'calendar_format';

  /// Save the calendar format to preferences
  static Future<void> saveCalendarFormat(CalendarFormat format) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_calendarFormatKey, format.name);
  }

  /// Load the calendar format from preferences
  /// Returns CalendarFormat.month as default if not found
  static Future<CalendarFormat> loadCalendarFormat() async {
    final prefs = await SharedPreferences.getInstance();
    final formatString = prefs.getString(_calendarFormatKey);

    if (formatString == null) {
      return CalendarFormat.month;
    }

    // Convert string back to CalendarFormat
    return CalendarFormat.values.firstWhere(
      (format) => format.name == formatString,
      orElse: () => CalendarFormat.month,
    );
  }

  /// Clear all preferences
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
