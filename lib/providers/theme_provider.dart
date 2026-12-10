import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  final SharedPreferences? preferences;
  ThemeProvider(this.preferences)
      : dark = preferences?.getBool('dark_mode') ?? false;
  bool dark;
  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await preferences?.setBool('dark_mode', value);
  }
}
