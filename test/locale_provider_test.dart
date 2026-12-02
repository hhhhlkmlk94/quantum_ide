import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quantum_ide/core/providers/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocaleNotifier & AppLocaleHelper', () {
    test('defaults to Simplified Chinese (zh)', () {
      final notifier = LocaleNotifier();
      expect(notifier.state, const Locale('zh'));
      expect(AppLocaleHelper.isZh, isTrue);
      expect(AppLocaleHelper.tr('中文', 'English', 'Русский'), '中文');
    });

    test('setLocale updates state and AppLocaleHelper', () async {
      final notifier = LocaleNotifier();
      await notifier.setLocale(const Locale('en'));
      expect(notifier.state, const Locale('en'));
      expect(AppLocaleHelper.tr('中文', 'English', 'Русский'), 'English');

      await notifier.setLocale(const Locale('ru'));
      expect(AppLocaleHelper.tr('中文', 'English', 'Русский'), 'Русский');
    });

    test('toggleLocale switches between zh and en', () async {
      final notifier = LocaleNotifier();
      expect(notifier.state, const Locale('zh'));
      await notifier.toggleLocale();
      expect(notifier.state, const Locale('en'));
      await notifier.toggleLocale();
      expect(notifier.state, const Locale('zh'));
    });
  });
}
