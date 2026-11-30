import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flauncher/widgets/settings/settings_theme.dart';
import 'package:flauncher/widgets/side_panel_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Two rows in a side panel, under the app's dark theme, with their titles styled the way the
/// settings pages style them: `Theme.of(context).textTheme.bodyMedium`.
Widget _panel() => MaterialApp(
      theme: ThemeData(brightness: Brightness.dark),
      home: Scaffold(
        body: SidePanelDialog(
          width: 380,
          child: Builder(
            builder: (context) => Column(
              children: [
                FocusableSettingsTile(
                  autofocus: true,
                  showChevron: true,
                  leading: const Icon(Icons.apps),
                  title: Text("Applications", style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () {},
                ),
                FocusableSettingsTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text("About", style: Theme.of(context).textTheme.bodyMedium),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

Color? _paintedColor(WidgetTester tester, Finder finder) {
  final span = tester.widget<RichText>(find.descendant(of: finder, matching: find.byType(RichText))).text as TextSpan;
  return span.style?.color ?? (span.children?.first as TextSpan?)?.style?.color;
}

Color? _textColor(WidgetTester tester, String text) => _paintedColor(tester, find.text(text));

Color? _iconColor(WidgetTester tester, IconData icon) => _paintedColor(tester, find.byIcon(icon));

void main() {
  testWidgets("the focused row's text and icon are black; the other rows stay white", (tester) async {
    await tester.pumpWidget(_panel());
    await tester.pumpAndSettle();

    expect(_textColor(tester, "Applications"), SettingsStyle.focusedForeground);
    expect(_iconColor(tester, Icons.apps), SettingsStyle.focusedForeground);
    expect(_textColor(tester, "About"), SettingsStyle.foreground);
    expect(_iconColor(tester, Icons.info_outline), SettingsStyle.foreground);
  });

  testWidgets("moving focus moves the black text to the next row", (tester) async {
    await tester.pumpWidget(_panel());
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(_textColor(tester, "Applications"), SettingsStyle.foreground);
    expect(_textColor(tester, "About"), SettingsStyle.focusedForeground);
  });

  test("the panel theme takes the colour out of text styles and keeps their size", () {
    final dark = ThemeData(brightness: Brightness.dark);
    final panel = settingsPanelTheme(dark);

    expect(dark.textTheme.bodyMedium!.color, isNotNull);
    expect(panel.textTheme.bodyMedium!.color, isNull);
    expect(panel.textTheme.bodyMedium!.inherit, isTrue);
    expect(panel.textTheme.bodyMedium!.fontSize, dark.textTheme.bodyMedium!.fontSize);
    expect(panel.textTheme.titleLarge!.fontWeight, dark.textTheme.titleLarge!.fontWeight);
  });
}
