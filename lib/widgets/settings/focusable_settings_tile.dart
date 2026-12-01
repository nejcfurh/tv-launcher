import 'package:flutter/material.dart';

import 'settings_theme.dart';

/// A single settings row.
///
/// The focus bar and the black-on-white text of the focused row live in [SettingsFocusCard];
/// this widget only lays out the leading icon, text and trailing control. OK/Enter invokes
/// [onPressed], and the row is a single focus target.
class FocusableSettingsTile extends StatelessWidget {
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final bool autofocus;

  /// Shows a disclosure chevron when no [trailing] widget is provided.
  final bool showChevron;

  const FocusableSettingsTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onPressed,
    this.autofocus = false,
    this.showChevron = false,
  });

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 14);

    return SettingsFocusCard(
      autofocus: autofocus,
      onPressed: onPressed,
      builder: (context, highlighted) {
        final foreground = SettingsForeground.of(context);
        return DefaultTextStyle.merge(
          style: baseTextStyle.copyWith(color: foreground),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 16),
              ],
              Expanded(
                child: subtitle != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          title,
                          const SizedBox(height: 2),
                          DefaultTextStyle.merge(
                            style: TextStyle(color: foreground.withValues(alpha: 0.6)),
                            child: subtitle!,
                          ),
                        ],
                      )
                    : title,
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ] else if (showChevron) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, size: 20, color: foreground.withValues(alpha: 0.5)),
              ],
            ],
          ),
        );
      },
    );
  }
}
