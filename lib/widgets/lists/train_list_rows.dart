import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/widgets/util/cm_base.dart';
import 'package:transportia/widgets/util/seach_results_table.dart';

class TrainListRows extends StatelessWidget {
  final List<ApiTrain> vehicles;
  final VoidCallback? reload;

  const TrainListRows({super.key, required this.vehicles, this.reload});

  @override
  Widget build(BuildContext context) {
    return SearchResultsTable<ApiTrain>(
      columns: [
        (
          'Fleet',
          75,
          (v) {
            context.go("/vehicle/${v.id}");
          },
        ),
        ('Class', 100, null),
        (
          'Operator',
          null,
          (v) {
            context.go("/operator/${v.operator?.id}");
          },
        ),
        // ('Garage', 150, null),
        ('Name', null, null),

        // ('Livery', null, null),
        // ('Badges', 70, null),
        ('Type', 150, null),
        ('Status', 90, null),
        ('Actions', 60, null),
      ],
      builder: (ApiTrain vehicle) {
        return (
          {
            'Fleet': Text(vehicle.fleet),
            'Operator': Text(vehicle.operator?.name ?? ""),
            'Garage': Text(vehicle.garage ?? ""),
            'Name': Text(vehicle.name ?? ""),
            'Class': Text(vehicle.classObj?.name ?? ""),
            // 'Livery': vehicle.livery != null
            //     ? Row(
            //         children: [
            //           LiveryView(livery: vehicle.livery!),
            //           const SizedBox(width: 4),
            //           Expanded(
            //             child: Text(
            //               vehicle.livery!.name,
            //               overflow: TextOverflow.ellipsis,
            //               maxLines: 1,
            //             ),
            //           ),
            //         ],
            //       )
            //     : const SizedBox.shrink(),
            // 'Badges': Wrap(children: [...vehicleIcons(vehicle)]),
            'Status': Text(vehicle.status.displayName),
            'Type': Text(vehicle.trainType.displayName),
            'Actions': Row(children: [createCm(context, [], vehicle)]),
          },
          vehicle.withdrawn ? Colors.red.withValues(alpha: 0.25) : null,
        );
      },
      items: vehicles,
    );
  }
}
