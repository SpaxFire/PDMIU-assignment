import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class PreferencesService {
  static const String _calendarFormatKey = 'calendar_format';
  static const String _isResponsiveKey = 'is_responsive';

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

  /// Save the isResponsive mode to preferences
  static Future<void> saveIsResponsive(bool isResponsive) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isResponsiveKey, isResponsive);
  }

  /// Load the isResponsive mode from preferences
  /// Returns false as default if not found
  static Future<bool> loadIsResponsive() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isResponsiveKey) ?? false;
  }

  /// Clear all preferences
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
