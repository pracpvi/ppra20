import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// App-wide user preferences (stored locally).
///
/// We keep *UI* settings separate from *Reader* settings because officers
/// want the chrome compact, but the rule text readable.
class SettingsController extends ChangeNotifier {
  // ---------------- UI (chrome) ----------------
  ThemeMode themeMode = ThemeMode.system;
  double fontScale = 1.0;

  /// Values: navy_teal, green_gold, slate_blue
  String paletteKey = 'navy_teal';
  bool compactDensity = true;

  /// Values: officer, bidder, student
  String roleLens = 'officer';

  /// Restore the last opened PPRA on next launch.
  String lastLibraryId = 'federal_ppra';

  // ---------------- Reader (rules text) ----------------
  /// Independent scale for rule content.
  double readerScale = 1.0;

  /// Stored values: serif, sans, mono
  /// (older builds used 'inter' for sans; we normalize to 'sans').
  String readerFontKey = 'serif';

  /// 0 = Auto (theme). Otherwise ARGB.
  int readerTextColor = 0;

  /// Line height multiplier.
  double readerLineHeight = 1.35;

  // ---------------- Insights (optional) ----------------
  /// City-level usage insights stored locally (opt-in).
  bool enableLocalInsights = false;

  Future<void> load() async {
    final box = Hive.box('settings');

    final t = box.get('theme', defaultValue: 'system') as String;
    themeMode = switch (t) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    fontScale = (box.get('fontScale', defaultValue: 1.0) as num).toDouble();
    paletteKey = box.get('paletteKey', defaultValue: 'navy_teal') as String;
    compactDensity = box.get('compactDensity', defaultValue: true) as bool;
    roleLens = box.get('roleLens', defaultValue: 'officer') as String;
    lastLibraryId = box.get('lastLibraryId', defaultValue: 'federal_ppra') as String;

    readerScale = (box.get('readerScale', defaultValue: 1.0) as num).toDouble();
    final rawFont = box.get('readerFontKey', defaultValue: 'serif') as String;
    // Back-compat: older builds stored 'inter' for the sans reader font.
    readerFontKey = rawFont == 'inter' ? 'sans' : rawFont;
    readerTextColor = box.get('readerTextColor', defaultValue: 0) as int;
    readerLineHeight = (box.get('readerLineHeight', defaultValue: 1.35) as num).toDouble();

    enableLocalInsights = box.get('enableLocalInsights', defaultValue: false) as bool;

    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Compatibility layer
  // ---------------------------------------------------------------------
  // Some UI screens reference these convenience getters/setters.
  // Keep them as thin aliases to avoid analyzer/build failures.

  /// Values: 'serif', 'sans', 'mono'
  String get readerFontFamily {
    switch (readerFontKey) {
      case 'sans':
      case 'inter':
        return 'sans';
      case 'mono':
        return 'mono';
      case 'serif':
      default:
        return 'serif';
    }
  }

  Future<void> setReaderFontFamily(String family) async {
    final normalized = family == 'inter' ? 'sans' : family;
    await setReaderFontKey(normalized);
  }

  /// 0=Auto, 1=Ink, 2=Slate
  int get readerTextColorMode {
    if (readerTextColor == 0) return 0;
    if (readerTextColor == 0xFF111827) return 1;
    if (readerTextColor == 0xFF334155) return 2;
    // Any custom ARGB is treated as Ink mode for UI purposes.
    return 1;
  }

  int get readerTextColorArgb {
    // If auto, provide a safe default; the UI will ignore it in auto mode.
    if (readerTextColor == 0) return 0xFF111827;
    return readerTextColor;
  }

  Future<void> setReaderTextColorMode(int mode) async {
    switch (mode) {
      case 0:
        await setReaderTextColor(0);
        break;
      case 2:
        await setReaderTextColor(0xFF334155);
        break;
      case 1:
      default:
        await setReaderTextColor(0xFF111827);
        break;
    }
  }

  // ---------------- UI setters ----------------
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await Hive.box('settings').put('theme',
        mode == ThemeMode.light ? 'light' : mode == ThemeMode.dark ? 'dark' : 'system');
    notifyListeners();
  }

  Future<void> setFontScale(double v) async {
    fontScale = v.clamp(0.85, 1.35);
    await Hive.box('settings').put('fontScale', fontScale);
    notifyListeners();
  }

  Future<void> setPaletteKey(String key) async {
    paletteKey = key;
    await Hive.box('settings').put('paletteKey', key);
    notifyListeners();
  }

  Future<void> setCompactDensity(bool v) async {
    compactDensity = v;
    await Hive.box('settings').put('compactDensity', v);
    notifyListeners();
  }

  Future<void> setRoleLens(String v) async {
    roleLens = v;
    await Hive.box('settings').put('roleLens', v);
    notifyListeners();
  }

  Future<void> setLastLibraryId(String id) async {
    lastLibraryId = id;
    await Hive.box('settings').put('lastLibraryId', id);
    notifyListeners();
  }

  // ---------------- Reader setters ----------------
  Future<void> setReaderScale(double v) async {
    readerScale = v.clamp(0.85, 1.60);
    await Hive.box('settings').put('readerScale', readerScale);
    notifyListeners();
  }

  Future<void> setReaderFontKey(String key) async {
    readerFontKey = key;
    await Hive.box('settings').put('readerFontKey', key);
    notifyListeners();
  }

  Future<void> setReaderTextColor(int argbOrZero) async {
    readerTextColor = argbOrZero;
    await Hive.box('settings').put('readerTextColor', readerTextColor);
    notifyListeners();
  }

  Future<void> setReaderLineHeight(double v) async {
    readerLineHeight = v.clamp(1.15, 1.80);
    await Hive.box('settings').put('readerLineHeight', readerLineHeight);
    notifyListeners();
  }

  // ---------------- Insights setters ----------------
  Future<void> setEnableLocalInsights(bool v) async {
    enableLocalInsights = v;
    await Hive.box('settings').put('enableLocalInsights', v);
    notifyListeners();
  }
}
