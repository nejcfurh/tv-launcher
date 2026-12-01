import 'dart:math' as math;

import 'package:flauncher/widgets/dock_band.dart' show kBandSlantDegrees;
import 'package:flutter/material.dart';

/// Shared visual language for the settings side panel, taken from Home: a near-black panel whose
/// inner edge slants like the dock tiles, flat rows, and a slanted white bar with black text on
/// the focused row (the white of the Watch button).
///
/// Everything here is deliberately cheap to paint. There is no [BackdropFilter], no [BoxShadow]
/// and no animated layout property: focus feedback is a single [CustomPaint], so a focus change
/// repaints one small row instead of the whole panel.
abstract final class SettingsStyle {
  /// Focus highlight animation. Snappy (90ms) for responsive TV D-pad navigation.
  static const Duration focusDuration = Duration(milliseconds: 90);

  /// Row geometry.
  static const EdgeInsets cardMargin = EdgeInsets.symmetric(horizontal: 8, vertical: 2);
  static const EdgeInsets cardPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

  /// Page header geometry.
  static const EdgeInsets headerPadding = EdgeInsets.fromLTRB(8, 6, 8, 8);

  static const double iconSize = 20;

  static const double panelWidth = 380;
  static const Color panelFill = Color(0xF00C0C0E);

  /// The panel edge and the focus bar lean like the dock tiles.
  static const double slantDegrees = kBandSlantDegrees;

  /// Horizontal run of the slant over [height].
  static double slantFor(double height) => height * math.tan(slantDegrees * math.pi / 180);

  /// Fills of the rows that draw their own surface (sections list, brightness).
  static const Color rowRestFill = Color(0x0AFFFFFF); // white @ 4%
  static const Color rowFocusFill = Color(0x1CFFFFFF); // white @ 11%

  /// Text and icons on a row, and on the focused row's white bar.
  static const Color foreground = Colors.white;
  static const Color focusedForeground = Color(0xFF111111);

  static Duration focusDurationFor(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return reduceMotion ? Duration.zero : focusDuration;
  }
}

/// The colour for text and icons at this point of a settings row: black on the focused row's
/// white bar, white elsewhere.
class SettingsForeground extends InheritedWidget {
  final Color color;

  const SettingsForeground({super.key, required this.color, required super.child});

  static Color of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsForeground>()?.color ?? SettingsStyle.foreground;

  @override
  bool updateShouldNotify(SettingsForeground oldWidget) => oldWidget.color != color;
}

/// [theme] with the colour taken out of every text style, so text in the settings panel follows
/// [DefaultTextStyle] and turns black on the focused row with no change to the pages.
///
/// [Theme.of] merges the text theme into the typography's geometry, whose styles do not inherit;
/// the merge would turn `inherit` off again and leave the text with no colour at all. The
/// geometry is swapped for one that inherits.
ThemeData settingsPanelTheme(ThemeData theme) {
  TextStyle? colourless(TextStyle? s) => s == null
      ? null
      : TextStyle(
          fontFamily: s.fontFamily,
          fontSize: s.fontSize,
          fontWeight: s.fontWeight,
          fontStyle: s.fontStyle,
          letterSpacing: s.letterSpacing,
          wordSpacing: s.wordSpacing,
          textBaseline: s.textBaseline,
          height: s.height,
          leadingDistribution: s.leadingDistribution,
        );
  TextTheme inheriting(TextTheme g) => TextTheme(
        displayLarge: g.displayLarge?.copyWith(inherit: true),
        displayMedium: g.displayMedium?.copyWith(inherit: true),
        displaySmall: g.displaySmall?.copyWith(inherit: true),
        headlineLarge: g.headlineLarge?.copyWith(inherit: true),
        headlineMedium: g.headlineMedium?.copyWith(inherit: true),
        headlineSmall: g.headlineSmall?.copyWith(inherit: true),
        titleLarge: g.titleLarge?.copyWith(inherit: true),
        titleMedium: g.titleMedium?.copyWith(inherit: true),
        titleSmall: g.titleSmall?.copyWith(inherit: true),
        bodyLarge: g.bodyLarge?.copyWith(inherit: true),
        bodyMedium: g.bodyMedium?.copyWith(inherit: true),
        bodySmall: g.bodySmall?.copyWith(inherit: true),
        labelLarge: g.labelLarge?.copyWith(inherit: true),
        labelMedium: g.labelMedium?.copyWith(inherit: true),
        labelSmall: g.labelSmall?.copyWith(inherit: true),
      );
  final t = theme.textTheme;
  final typography = theme.typography;
  return theme.copyWith(
    typography: typography.copyWith(
      englishLike: inheriting(typography.englishLike),
      dense: inheriting(typography.dense),
      tall: inheriting(typography.tall),
    ),
    textTheme: TextTheme(
      displayLarge: colourless(t.displayLarge),
      displayMedium: colourless(t.displayMedium),
      displaySmall: colourless(t.displaySmall),
      headlineLarge: colourless(t.headlineLarge),
      headlineMedium: colourless(t.headlineMedium),
      headlineSmall: colourless(t.headlineSmall),
      titleLarge: colourless(t.titleLarge),
      titleMedium: colourless(t.titleMedium),
      titleSmall: colourless(t.titleSmall),
      bodyLarge: colourless(t.bodyLarge),
      bodyMedium: colourless(t.bodyMedium),
      bodySmall: colourless(t.bodySmall),
      labelLarge: colourless(t.labelLarge),
      labelMedium: colourless(t.labelMedium),
      labelSmall: colourless(t.labelSmall),
    ),
  );
}

/// Title block used at the top of every settings page: a bold, left-aligned title over a rule.
class SettingsPageHeader extends StatelessWidget {
  final String title;

  const SettingsPageHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: SettingsStyle.headerPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 8),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.15),
            ),
          ),
          const SizedBox(height: 14),
          const SettingsHairline(),
        ],
      ),
    );
  }
}

/// A one pixel rule.
class SettingsHairline extends StatelessWidget {
  final double opacity;

  const SettingsHairline({super.key, this.opacity = 1});

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: Colors.white.withValues(alpha: 0.12 * opacity));
}

/// Separator between logical groups of rows inside a settings page.
class SettingsSectionDivider extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const SettingsSectionDivider({
    super.key,
    this.margin = const EdgeInsets.fromLTRB(16, 10, 40, 10),
  });

  @override
  Widget build(BuildContext context) => Padding(padding: margin, child: const SettingsHairline());
}

/// A focusable settings row. On focus a slanted white bar fades in behind it and its text and
/// icons turn black ([SettingsForeground], [DefaultTextStyle], [IconTheme]).
///
/// The [builder] is rebuilt only when the highlight state changes, never on animation ticks,
/// which keeps focus navigation at a stable frame rate.
class SettingsFocusCard extends StatefulWidget {
  final Widget Function(BuildContext context, bool highlighted) builder;
  final VoidCallback? onPressed;
  final ValueChanged<bool>? onFocusChange;
  final bool autofocus;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  const SettingsFocusCard({
    super.key,
    required this.builder,
    this.onPressed,
    this.onFocusChange,
    this.autofocus = false,
    this.margin = SettingsStyle.cardMargin,
    this.padding = SettingsStyle.cardPadding,
  });

  @override
  State<SettingsFocusCard> createState() => _SettingsFocusCardState();
}

class _SettingsFocusCardState extends State<SettingsFocusCard> with SingleTickerProviderStateMixin {
  late final AnimationController _highlight = AnimationController(
    vsync: this,
    duration: SettingsStyle.focusDuration,
  );
  Duration _duration = SettingsStyle.focusDuration;
  bool _focused = false;
  bool _hovered = false;

  bool get _highlighted => _focused || _hovered;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the platform "reduce motion" setting.
    _duration = SettingsStyle.focusDurationFor(context);
  }

  @override
  void dispose() {
    _highlight.dispose();
    super.dispose();
  }

  void _syncHighlight() {
    final target = _highlighted ? 1.0 : 0.0;
    if (_duration == Duration.zero) {
      _highlight.value = target;
    } else {
      _highlight.animateTo(target, duration: _duration, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = _highlighted ? SettingsStyle.focusedForeground : SettingsStyle.foreground;
    final content = Padding(
      padding: widget.padding,
      child: SettingsForeground(
        color: foreground,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foreground),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground, size: SettingsStyle.iconSize),
            child: Builder(builder: (context) => widget.builder(context, _highlighted)),
          ),
        ),
      ),
    );

    return Padding(
      padding: widget.margin,
      child: RepaintBoundary(
        child: Actions(
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onPressed?.call()),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => widget.onPressed?.call()),
          },
          child: MouseRegion(
            cursor: widget.onPressed == null ? MouseCursor.defer : SystemMouseCursors.click,
            onEnter: (_) {
              if (!_hovered) {
                setState(() => _hovered = true);
                _syncHighlight();
              }
            },
            onExit: (_) {
              if (_hovered) {
                setState(() => _hovered = false);
                _syncHighlight();
              }
            },
            child: Focus(
              autofocus: widget.autofocus,
              onFocusChange: (focused) {
                if (_focused != focused) {
                  setState(() => _focused = focused);
                  _syncHighlight();
                  widget.onFocusChange?.call(focused);
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onPressed,
                child: CustomPaint(
                  painter: SettingsFocusBarPainter(progress: _highlight),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The slanted white bar behind a focused settings row, faded in by [progress].
class SettingsFocusBarPainter extends CustomPainter {
  final Animation<double> progress;

  SettingsFocusBarPainter({required this.progress}) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value.clamp(0.0, 1.0);
    if (size.isEmpty || t <= 0.001) return;
    final slant = SettingsStyle.slantFor(size.height);
    final bar = Path()
      ..moveTo(slant, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - slant, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bar, Paint()..color = Colors.white.withValues(alpha: t));
  }

  @override
  bool shouldRepaint(covariant SettingsFocusBarPainter oldDelegate) => oldDelegate.progress != progress;
}
