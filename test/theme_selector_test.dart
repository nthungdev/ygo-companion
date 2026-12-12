import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ygo_companion/states/theme_state.dart';
import 'package:ygo_companion/widgets/theme_selector.dart';

Future<ThemeState> pumpSelector(
  WidgetTester tester, {
  Brightness systemBrightness = Brightness.light,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final themeState = ThemeState(await SharedPreferences.getInstance());
  tester.platformDispatcher.platformBrightnessTestValue = systemBrightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  await tester.pumpWidget(
    ChangeNotifierProvider<ThemeState>.value(
      value: themeState,
      child: Consumer<ThemeState>(
        builder: (context, state, _) => MaterialApp(
          themeMode: state.mode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: const Scaffold(
            body: Column(children: [
              ThemeSectionHeader(),
              ThemeRadioList(),
            ]),
          ),
        ),
      ),
    ),
  );
  return themeState;
}

Finder optionFor(String title) =>
    find.widgetWithText(RadioListTile<ThemeMode>, title);

/// The mode of the one selected option. Fails if more than one is selected.
ThemeMode selectedMode(WidgetTester tester) {
  final selected = tester
      .widgetList<RadioListTile<ThemeMode>>(
          find.byType(RadioListTile<ThemeMode>))
      .where((tile) =>
          RadioGroup.maybeOf<ThemeMode>(tester.element(find.byWidget(tile)))
              ?.groupValue ==
          tile.value)
      .map((tile) => tile.value)
      .toList();
  expect(selected, hasLength(1));
  return selected.single;
}

void main() {
  group('theme selector', () {
    testWidgets('shows System, Light and Dark under a Theme heading',
        (tester) async {
      await pumpSelector(tester);
      expect(find.text('Theme'), findsOneWidget);
      expect(optionFor('System'), findsOneWidget);
      expect(optionFor('Light'), findsOneWidget);
      expect(optionFor('Dark'), findsOneWidget);
    });

    testWidgets('selects System by default', (tester) async {
      await pumpSelector(tester);
      expect(selectedMode(tester), ThemeMode.system);
    });

    for (final (label, mode) in [
      ('Light', ThemeMode.light),
      ('Dark', ThemeMode.dark),
      ('System', ThemeMode.system),
    ]) {
      testWidgets('selecting $label selects only that option', (tester) async {
        // Start on a different mode so the tap is a real change.
        final start = mode == ThemeMode.light ? 'dark' : 'light';
        final state = await pumpSelector(tester, prefs: {'themeMode': start});
        await tester.tap(optionFor(label));
        await tester.pumpAndSettle();
        expect(state.mode, mode);
        expect(selectedMode(tester), mode);
      });
    }

    testWidgets('System follows the device theme', (tester) async {
      await pumpSelector(tester, systemBrightness: Brightness.dark);
      final brightness =
          Theme.of(tester.element(find.byType(ThemeRadioList))).brightness;
      expect(brightness, Brightness.dark);
    });
  });

  group('persistence', () {
    test('each mode survives a restart', () async {
      for (final mode in ThemeMode.values) {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await ThemeState(prefs).switchMode(
          mode == ThemeMode.system ? ThemeMode.dark : mode,
        );
        await ThemeState(prefs).switchMode(mode);
        expect(ThemeState(prefs).mode, mode);
      }
    });
  });

  group('legacy darkTheme value', () {
    Future<ThemeMode> loadWith(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      return ThemeState(await SharedPreferences.getInstance()).mode;
    }

    test('nothing saved maps to System', () async {
      expect(await loadWith({}), ThemeMode.system);
    });

    test('darkTheme true maps to Dark', () async {
      expect(await loadWith({'darkTheme': true}), ThemeMode.dark);
    });

    test('darkTheme false maps to Light', () async {
      expect(await loadWith({'darkTheme': false}), ThemeMode.light);
    });

    test('themeMode wins over the legacy value', () async {
      expect(
        await loadWith({'darkTheme': true, 'themeMode': 'system'}),
        ThemeMode.system,
      );
    });

    testWidgets('legacy dark shows Dark selected', (tester) async {
      await pumpSelector(tester, prefs: {'darkTheme': true});
      expect(selectedMode(tester), ThemeMode.dark);
    });
  });
}
