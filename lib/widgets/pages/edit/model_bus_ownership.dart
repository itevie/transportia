import 'package:dawn_ui_flutter/prompts/prompts.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/model_bus.dart';
import 'package:transportia/api/model_bus_ownership.dart';
import 'package:transportia/main.dart';
import 'package:transportia/widgets/inputs/search_field_text.dart';
import 'package:transportia/widgets/object/model_bus.dart';
import 'package:transportia/widgets/util/edit_object.dart';
import 'package:transportia/widgets/util/toasts.dart';

class ModelBusOwnershipEditPage extends StatefulWidget {
  final ApiModelBusOwnership ownership;

  const ModelBusOwnershipEditPage({super.key, required this.ownership});

  @override
  State<ModelBusOwnershipEditPage> createState() =>
      _ModelBusOwnershipEditPageState();
}

class _ModelBusOwnershipEditPageState extends State<ModelBusOwnershipEditPage> {
  late ApiModelBusOwnership ownership;

  late TextEditingController defects;
  late TextEditingController cert;

  @override
  void initState() {
    super.initState();

    ownership = widget.ownership;
    defects = TextEditingController(text: ownership.defects);
    cert = TextEditingController(text: ownership.certificateNumber?.toString());
  }

  ApiModelBusOwnership make() {
    return ApiModelBusOwnership(
      id: ownership.id,
      defects: defects.text,
      userId: ownership.userId,
      modelBusId: ownership.modelBusId,
      modelBus: ownership.modelBus,
      createdAt: ownership.createdAt,
    );
  }

  void save() async {
    if (cert.text.isNotEmpty && int.tryParse(cert.text) == null) {
      showErrorPrompt(context, "Invalid cert #! It must be only numbers.");
      return;
    }

    await ownership.updateModelBusOwnership(
      defects: defects.text,
      certificateNumber: cert.text.isEmpty ? null : int.parse(cert.text),
    );

    // ignore: use_build_context_synchronously
    showSuccessToast(context, "Ownership updated!");

    if (lastUri != null) context.go(lastUri!);
  }

  @override
  Widget build(BuildContext context) {
    return EditObjectPage(
      onSave: () async {
        save();
      },
      title: "Edit Model Bus Ownership",
      options: [
        SizedBox(
          width: 250,
          child: Row(
            children: [
              Expanded(
                child: InputTextField(
                  label: "Cert #",
                  controller: cert,
                  onChanged: (value) => {setState(() {})},
                ),
              ),
              // Tooltip(message: "", child: const Icon(Icons.info_rounded)),
            ],
          ),
        ),
        SizedBox(
          width: 250,
          child: InputTextField(
            label: "Defects",
            controller: defects,
            onChanged: (value) => {setState(() {})},
          ),
        ),
      ],
      child: ModelBusCard(
        model: ModelBusWithOwnership(model: make().modelBus, ownership: make()),
      ),
    );
  }
}
