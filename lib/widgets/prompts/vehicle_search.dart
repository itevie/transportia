import 'package:flutter/material.dart';
import 'package:transportia/api/bt_vehicle.dart';
import 'package:transportia/widgets/object/small/vehicle.dart';
import 'package:transportia/widgets/prompts/generic_search.dart';

Future<ApiBtVehicle?> showvehicleSearchPrompt({
  required BuildContext context,
}) async {
  final value = await showSearchPrompt<ApiBtVehicle>(
    title: "Search Vehicles",
    context: context,
    search: (q) async {
      var results = await ApiBtVehicle.search(search: q);
      return results.items;
    },
    widgetBuilder: (v) => VehicleSmall(vehicle: v),
  );

  return value;
}
