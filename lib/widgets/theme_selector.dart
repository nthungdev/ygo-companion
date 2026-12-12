import 'package:flutter/material.dart';

import 'package:ygo_companion/states/theme_state.dart';
import 'package:ygo_companion/utils/companion_theme.dart';

/// Section heading for the theme selection.
class ThemeSectionHeader extends StatelessWidget {
  const ThemeSectionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          "Theme",
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Radio list with one option per [ThemeMode]: System, Light and Dark.
///
/// Exactly one option is selected. System follows the device theme.
class ThemeRadioList extends StatelessWidget {
  const ThemeRadioList({super.key});

  static const _options = <(ThemeMode, String)>[
    (ThemeMode.system, "System"),
    (ThemeMode.light, "Light"),
    (ThemeMode.dark, "Dark"),
  ];

  @override
  Widget build(BuildContext context) {
    final themeState = ThemeState.of(context);

    return RadioGroup<ThemeMode>(
      groupValue: themeState.mode,
      onChanged: (mode) {
        if (mode != null) themeState.switchMode(mode);
      },
      child: Column(
        children: [
          for (final (mode, label) in _options)
            RadioListTile<ThemeMode>(
              value: mode,
              title: Text(label),
              subtitle: mode == ThemeMode.system
                  ? const Text("Follow device setting")
                  : null,
              activeColor: CompanionTheme.primaryColor,
            ),
        ],
      ),
    );
  }
}
