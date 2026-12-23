import 'package:flutter/material.dart';
import 'package:transportia/widgets/util/sub_text.dart';

Widget shortcutTooltip(
  BuildContext context, {
  required String message,
  required String shortcut,
  required Widget child,
}) => Tooltip(
  richMessage: WidgetSpan(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        shortcutText(context, shortcut: shortcut),
        const SizedBox(width: 8),
        Text(message),
      ],
    ),
  ),
  child: child,
);

Widget shortcutText(
  BuildContext context, {
  required String shortcut,
  bool small = false,
}) => DecoratedBox(
  decoration: BoxDecoration(
    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    borderRadius: BorderRadius.circular(4),
  ),
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    child: small
        ? SubText(shortcut)
        : Text(shortcut, style: TextStyle(fontSize: 11)),
  ),
);
