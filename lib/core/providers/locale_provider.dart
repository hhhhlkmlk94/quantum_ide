import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quantum_ide/l10n/app_localizations.dart';

class AppLocaleHelper {
  static String currentLanguageCode = 'zh';
  static bool get isZh => currentLanguageCode == 'zh';
  static bool get isRu => currentLanguageCode == 'ru';

  static String tr(String zh, String en, [String? ru]) {
    if (currentLanguageCode == 'zh') return zh;
    if (currentLanguageCode == 'ru' && ru != null) return ru;
    return en;
  }

  static String byContext(
    BuildContext context,
    String zh,
    String en, [
    String? ru,
  ]) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? currentLanguageCode;
    if (code == 'zh') return zh;
    if (code == 'ru' && ru != null) return ru;
    return en;
  }
}

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('zh')) {
    AppLocaleHelper.currentLanguageCode = 'zh';
    _loadLocale();
  }

  static const _keyLocale = 'app_locale';

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_keyLocale);
    if (langCode != null) {
      AppLocaleHelper.currentLanguageCode = langCode;
      state = Locale(langCode);
    }
  }

  Future<void> setLocale(Locale locale) async {
    AppLocaleHelper.currentLanguageCode = locale.languageCode;
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocale, locale.languageCode);
  }

  Future<void> toggleLocale() async {
    if (state.languageCode == 'zh') {
      await setLocale(const Locale('en'));
    } else {
      await setLocale(const Locale('zh'));
    }
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

final localizationsProvider = Provider<AppLocalizations>((ref) {
  final locale = ref.watch(localeProvider);
  return lookupAppLocalizations(locale);
});

