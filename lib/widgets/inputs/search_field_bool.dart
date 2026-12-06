import 'package:flutter/material.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class InputBoolField extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool? value;
  final ValueChanged<bool?> onChanged;
  final VoidCallback? onPostLoad;
  final bool tristate;

  const InputBoolField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onPostLoad,
    this.tristate = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          tristate: tristate,
          value: value,
          onChanged: (value) {
            onChanged(value);
            onPostLoad?.call();
          },
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              const SizedBox(height: 4),
              if (subtitle != null) SubText(subtitle!),
            ],
          ),
        ),
      ],
    );
  }
}
