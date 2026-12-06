import 'package:flutter/material.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class TramSmall extends StatelessWidget {
  final ApiTrain vehicle;

  const TramSmall({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final subText = [
      vehicle.classObj?.name,
      vehicle.operator?.name,
      vehicle.livery?.name,
    ].whereType<String>().where((e) => e.isNotEmpty).join(' - ');

    return Row(
      children: [
        // if (!isLinux()) ...[
        //   vehicle.livery == null
        //       ? const SizedBox(width: 24)
        //       : LiveryView(livery: vehicle.livery!),
        //   const SizedBox(width: 8),
        // ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(vehicle.fleet, overflow: TextOverflow.ellipsis),
            if (subText.isNotEmpty) SubText(subText),
          ],
        ),
      ],
    );
  }
}
