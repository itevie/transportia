import 'package:flutter/material.dart';
import 'package:transportia/api/bt_vehicle.dart';
import 'package:transportia/util/util.dart';
import 'package:transportia/widgets/livery/livery.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class VehicleSmall extends StatelessWidget {
  final ApiBtVehicle vehicle;

  const VehicleSmall({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final subText = [
      vehicle.vehicleType?.name,
      vehicle.operator?.displayName,
      vehicle.livery?.name,
    ].whereType<String>().where((e) => e.isNotEmpty).join(' - ');

    return Row(
      children: [
        if (!isLinux()) ...[
          vehicle.livery == null
              ? const SizedBox(width: 24)
              : LiveryView(livery: vehicle.livery!),
          const SizedBox(width: 8),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(vehicle.displayName, overflow: TextOverflow.ellipsis),
            if (subText.isNotEmpty) SubText(subText),
          ],
        ),
      ],
    );
  }
}
