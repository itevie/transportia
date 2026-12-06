import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/bt_vehicle.dart';
import 'package:transportia/main.dart';
import 'package:transportia/widgets/inputs/search_field.dart';
import 'package:transportia/widgets/inputs/search_field_text.dart';
import 'package:transportia/widgets/prompts/livery_search.dart';
import 'package:transportia/widgets/prompts/operator_search.dart';
import 'package:transportia/widgets/prompts/vehicle_type_search.dart';
import 'package:transportia/widgets/util/sub_text.dart';
import 'package:transportia/widgets/util/edit_object.dart';
import 'package:transportia/widgets/inputs/search_field_bool.dart';
import 'package:transportia/widgets/object/vehicle_card.dart';
import 'package:transportia/widgets/util/toasts.dart';

class VehicleEditPage extends StatefulWidget {
  final ApiBtVehicle vehicle;

  const VehicleEditPage({super.key, required this.vehicle});

  @override
  State<VehicleEditPage> createState() => _VehicleEditPageState();
}

class _VehicleEditPageState extends State<VehicleEditPage> {
  late ApiBtVehicle vehicle;
  bool trainingVehicle = false;
  bool demonstrator = false;
  bool openTop = false;

  late TextEditingController fleetController;
  late TextEditingController regController;

  @override
  void initState() {
    super.initState();

    vehicle = widget.vehicle;
    trainingVehicle = widget.vehicle.trainingVehicle;
    demonstrator = widget.vehicle.demonstrator;
    openTop = widget.vehicle.openTop;

    fleetController = TextEditingController();
    regController = TextEditingController();
  }

  void reload() async {
    final vehicle = await ApiBtVehicle.get(this.vehicle.id);

    // TODO: Add proper error message
    if (vehicle == null) return;

    setState(() {
      this.vehicle = vehicle;
    });
  }

  ApiBtVehicle make() {
    return widget.vehicle.copyWith(
      trainingVehicle: trainingVehicle,
      demonstrator: demonstrator,
      openTop: openTop,
    );
  }

  @override
  Widget build(BuildContext context) {
    return EditObjectPage(
      onSave: () async {
        await vehicle.updateVehicle(
          trainingVehicle: trainingVehicle,
          demonstrator: demonstrator,
          openTop: openTop,
        );
        reload();
        // ignore: use_build_context_synchronously
        showSuccessToast(context, "Saved vehicle details!");
        if (lastUri != null) context.go(lastUri!);
      },
      title: "Edit vehicle ${widget.vehicle.reg} (${widget.vehicle.fleet})",
      options: [
        if (vehicle.source != "bustimes.org") ...[
          SizedBox(
            width: 250,
            child: InputTextField(
              label: "Fleet",
              controller: fleetController,
              onChanged: (value) => {setState(() {})},
            ),
          ),
          SizedBox(
            width: 250,
            child: InputTextField(
              label: "Reg",
              controller: regController,
              onChanged: (value) => {setState(() {})},
            ),
          ),
          SizedBox(
            width: 250,
            child: InputSelectionField(
              label: "Vehicle Type",
              value: null,
              onSearch: showVehicleTypeSearchPrompt,
              displayValue: (v) => v?.name ?? "",
              onChanged: (v) {
                // setState(() {
                //   operator = v;
                // });
              },
            ),
          ),
          SizedBox(
            width: 250,
            child: InputSelectionField(
              label: "Operator",
              value: null,
              onSearch: showOperatorSearchPrompt,
              displayValue: (v) => v?.displayName ?? "",
              onChanged: (v) {
                // setState(() {
                //   operator = v;
                // });
              },
            ),
          ),
          SizedBox(
            width: 250,
            child: InputSelectionField(
              label: "Livery",
              value: null,
              onSearch: showLiverySearchPrompt,
              displayValue: (v) => v?.name ?? "",
              onChanged: (v) {
                // setState(() {
                //   operator = v;
                // });
              },
            ),
          ),
        ],
        SizedBox(
          width: 250,
          child: InputBoolField(
            label: "Training Vehicle?",
            value: trainingVehicle,
            onChanged: (v) {
              setState(() {
                trainingVehicle = v ?? false;
              });
            },
          ),
        ),
        SizedBox(
          width: 250,
          child: InputBoolField(
            label: "Demonstrator?",
            value: demonstrator,
            onChanged: (v) {
              setState(() {
                demonstrator = v ?? false;
              });
            },
          ),
        ),
        SizedBox(
          width: 250,
          child: InputBoolField(
            label: "Open Top?",
            value: openTop,
            onChanged: (v) {
              setState(() {
                openTop = v ?? false;
              });
            },
          ),
        ),

        const SizedBox(height: 8),

        SizedBox(
          width: 250,
          child: SubText(
            "All other details are from bustimes.org and cannot be changed",
          ),
        ),
      ],
      child: VehicleCard(vehicle: make(), dummy: true),
    );
  }
}
