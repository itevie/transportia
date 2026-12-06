import 'package:flutter/material.dart';

class SubText extends StatelessWidget {
  final String text;
  final TextAlign? textAlign;

  const SubText(this.text, {super.key, this.textAlign});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: Colors.grey),
    );
  }
}
