import 'package:shared_preferences/shared_preferences.dart';

class IntroVideoPreferenceStore {
  static const _enabledKey = 'intro_video_enabled';

  static Future<bool> isEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_enabledKey) ?? true;
  }

  static Future<void> setEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_enabledKey, enabled);
    if (!saved) {
      throw StateError('Could not save the introductory video preference.');
    }
  }
}
