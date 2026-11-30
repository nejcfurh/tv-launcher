import 'dart:math' as math;

import 'package:flauncher/actions.dart';
import 'package:flutter/material.dart';

import 'settings/settings_theme.dart';

/// The sliding settings surface: a full-height, near-black panel whose inner edge slants, as in
/// [SettingsStyle]. Deliberately avoids [BackdropFilter] and elevation shadows, both of which
/// force expensive offscreen layers on TV GPUs.
class SidePanelDialog extends StatelessWidget {
  final Widget child;
  final double width;
  final bool isRightSide;

  /// Angle of the inner edge from vertical.
  static const double edgeSlantDegrees = 5;

  const SidePanelDialog({
    required this.child,
    this.width = 250,
    this.isRightSide = false,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final slant = height * math.tan(edgeSlantDegrees * math.pi / 180);
    final theme = Theme.of(context);

    return Align(
      alignment: isRightSide ? Alignment.centerRight : Alignment.centerLeft,
      child: ClipPath(
        clipper: _SlantedEdgeClipper(slant: slant, isRightSide: isRightSide),
        // The wedge the slant takes is added to [width], so the content keeps its width.
        child: SizedBox(
          width: width + slant,
          height: height,
          child: ColoredBox(
            color: SettingsStyle.panelFill,
            child: Material(
              color: Colors.transparent,
              child: Theme(
                data: settingsPanelTheme(theme),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: SettingsStyle.foreground),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16 + (isRightSide ? slant : 0),
                      right: 16 + (isRightSide ? 0 : slant),
                      top: 16,
                      bottom: 16,
                    ),
                    child: Actions(
                      actions: {BackIntent: BackAction(context)},
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full width at the top; the inner edge comes in by [slant] at the bottom.
class _SlantedEdgeClipper extends CustomClipper<Path> {
  final double slant;
  final bool isRightSide;

  const _SlantedEdgeClipper({required this.slant, required this.isRightSide});

  @override
  Path getClip(Size size) => isRightSide
      ? (Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(slant, size.height)
          ..close())
      : (Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width - slant, size.height)
          ..lineTo(0, size.height)
          ..close());

  @override
  bool shouldReclip(covariant _SlantedEdgeClipper oldClipper) =>
      oldClipper.slant != slant || oldClipper.isRightSide != isRightSide;
}
