import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/api/train_livery.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/api/train_class.dart';
import 'package:transportia/widgets/prompts/train.dart';
import 'package:transportia/widgets/prompts/train_operator.dart';
import 'package:transportia/widgets/prompts/train_class.dart';
import 'package:transportia/widgets/inputs/search_field.dart';
import 'package:transportia/widgets/util/detail_chip.dart';
import 'package:transportia/widgets/util/shortcut_tooltip.dart';

class TrainPhotoDetailsBit extends StatefulWidget {
  final ApiPhoto photo;
  final bool isEditing;
  final VoidCallback cancelEdit;

  const TrainPhotoDetailsBit({
    super.key,
    required this.photo,
    required this.isEditing,
    required this.cancelEdit,
  });

  @override
  State<TrainPhotoDetailsBit> createState() => TrainPhotoDetailsBitState();
}

class TrainPhotoDetailsBitState extends State<TrainPhotoDetailsBit> {
  late ApiPhoto photo;

  late TextEditingController fleet;

  ApiTrainClass? vt;
  ApiTrainLivery? livery;
  ApiTrainOperator? operator;
  ApiTrain? vehicle;

  bool overwriteMatched = true;

  @override
  void initState() {
    super.initState();

    photo = widget.photo;

    fleet = TextEditingController();

    fleet.text = photo.train?.fleet ?? "";
    vt = photo.train?.classObj;
    livery = photo.train?.livery;
    operator = photo.train?.operator;
    vehicle = photo.train?.matchedVehicle;
    // overwriteMatched = photo.train?.overrideMatch ?? false;
  }

  void save() async {
    await photo.train!.updateDetails(
      fleet: fleet.text.isEmpty ? null : fleet.text,
      classId: vt?.id,
      operatorId: operator?.id,
      overrideMatch: overwriteMatched,
      matchedVehicleId: vehicle?.id,
    );

    final loaded = await ApiPhoto.fetch(photo.id);

    setState(() {
      photo = loaded;
    });

    widget.cancelEdit();
  }

  KeyEventResult handleKey(KeyEvent ev) {
    switch (ev.logicalKey) {
      case LogicalKeyboardKey.keyV:
        getTrain();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.keyT:
        getTrainClass();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.keyO:
        setState(() {
          overwriteMatched = !overwriteMatched;
        });
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void getTrain() async {
    final value = await showTrainSearchPrompt(context: context);
    if (value == null) return;
    setState(() {
      vehicle = value;
    });
  }

  void getTrainClass() async {
    final value = await showTrainClassSearchPrompt(context: context);
    if (value == null) return;
    setState(() {
      vt = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final details = photo.train!;

    if (widget.isEditing) {
      return Column(
        children: [
          TextField(
            controller: fleet,
            decoration: InputDecoration(hintText: "Fleet #"),
          ),
          const SizedBox(height: 4),
          // InputSelectionField(
          //   label: "Livery",
          //   value: livery,
          //   onSearch: ShowTram,
          //   displayValue: (v) => v.name,
          //   onChanged: (v) {
          //     setState(() {
          //       livery = v;
          //     });
          //   },
          // ),
          // const SizedBox(height: 4),
          shortcutTooltip(
            context,
            message: "Edit Class",
            shortcut: "t",
            child: InputSelectionField(
              label: "Class",
              value: vt,
              onSearch: showTrainClassSearchPrompt,
              displayValue: (v) => v.name,
              onChanged: (v) {
                setState(() {
                  vt = v;
                });
              },
            ),
          ),
          const SizedBox(height: 4),
          InputSelectionField(
            label: "Operator",
            value: operator,
            onSearch: showTrainOperatorSearchPrompt,
            displayValue: (v) => v.name,
            onChanged: (v) {
              setState(() {
                operator = v;
              });
            },
          ),
          const SizedBox(height: 4),
          shortcutTooltip(
            context,
            message: "Edit Train",
            shortcut: "v",
            child: InputSelectionField(
              label: "Vehicle",
              value: vehicle,
              onSearch: showTrainSearchPrompt,
              displayValue: (v) => v.displayName,
              onChanged: (v) {
                setState(() {
                  vehicle = v;
                });
              },
            ),
          ),
          const SizedBox(height: 4),
          // Row(
          //   children: [
          //     shortcutTooltip(
          //       context,
          //       message: "Change",
          //       shortcut: "o",
          //       child: Checkbox(
          //         value: overwriteMatched,
          //         onChanged: (v) {
          //           if (v == null) return;
          //           setState(() {
          //             overwriteMatched = v;
          //           });
          //         },
          //       ),
          //     ),
          //     Text("Overwrite Vehicle"),
          //     Spacer(),
          //     Tooltip(
          //       message:
          //           "If selected, your own details will take precedence over the matched vehicle.\nE.g. if this is selected and you have a matched vehicle, the fleet you type here will be used instead.\nUse this if a vehicle has changed after you uploaded your photo.",
          //       child: const Icon(Icons.help),
          //     ),
          //   ],
          // ),
        ],
      );
    }

    return Column(
      children: [
        if (details.dFleet != null)
          DetailChip(
            contents: Text(details.dFleet!),
            icon: Icons.numbers,
            onClick: () {},
          ),

        if (details.dVehicleType != null) ...[
          const SizedBox(height: 4),
          DetailChip(
            contents: Text(details.dVehicleType?.name ?? ""),
            icon: Icons.train,
            onClick: () {},
          ),
        ],
        if (details.dOperator != null) ...[
          const SizedBox(height: 4),
          DetailChip(
            contents: Text(details.dOperator?.name ?? ""),
            icon: Icons.business,
            onClick: () {},
          ),
        ],
      ],
    );
  }
}
