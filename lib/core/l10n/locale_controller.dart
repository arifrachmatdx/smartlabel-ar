import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bahasa aplikasi yang dipilih pengguna, tersimpan di perangkat.
class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();
  static const _key = 'app_locale';

  Locale _locale = const Locale('id');

  Locale get locale => _locale;

  /// Memuat bahasa tersimpan. Jika belum ada, mengikuti bahasa perangkat.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'en' || saved == 'id') {
      _locale = Locale(saved!);
    } else {
      final device =
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      _locale = device == 'en' ? const Locale('en') : const Locale('id');
    }
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode;
    if (code != 'id' && code != 'en') return;
    if (code == _locale.languageCode) return;
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }

  @visibleForTesting
  void reset([Locale locale = const Locale('id')]) {
    _locale = locale;
    notifyListeners();
  }
}
