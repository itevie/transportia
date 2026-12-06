import 'package:dawn_ui_flutter/prompts/prompts.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/checklist.dart';
import 'package:transportia/main.dart';
import 'package:transportia/widgets/inputs/search_field_bool.dart';
import 'package:transportia/widgets/inputs/search_field_text.dart';
import 'package:transportia/widgets/prompts/todo.dart';
import 'package:transportia/widgets/util/edit_object.dart';

class ChecklistEditPage extends StatefulWidget {
  final ApiChecklist checklist;

  const ChecklistEditPage({super.key, required this.checklist});

  @override
  State<ChecklistEditPage> createState() => _ChecklistEditPageState();
}

class _ChecklistEditPageState extends State<ChecklistEditPage> {
  late ApiChecklist checklist;

  late TextEditingController title;
  late TextEditingController description;

  @override
  void initState() {
    super.initState();

    checklist = widget.checklist;
    title = TextEditingController(text: checklist.title);
    description = TextEditingController(text: checklist.description);
  }

  void save() async {
    await checklist.update(
      title.text,
      description.text.isEmpty ? null : description.text,
    );

    if (lastUri != null) context.go(lastUri!);
  }

  @override
  Widget build(BuildContext context) {
    return EditObjectPage(
      onSave: () async {
        save();
      },
      title: "Edit Checklist",
      options: [
        SizedBox(
          width: 250,
          child: InputTextField(
            label: "Title",
            controller: title,
            onChanged: (value) => {setState(() {})},
          ),
        ),
        SizedBox(
          width: 250,
          child: TextField(
            controller: description,
            maxLines: 3,
            decoration: InputDecoration(labelText: "Description"),
          ),
        ),
        SizedBox(
          width: 250,
          child: InputBoolField(
            label: "Link from photos?",
            subtitle:
                "E.g. you upload a photo of MX08 UDN, it will be automatically checked off.",
            value: false,
            onChanged: (v) {
              todo(context);
            },
          ),
        ),

        SizedBox(
          width: 250,
          child: InputBoolField(
            label: "Public",
            subtitle:
                "Allow anyone to see this checklist and see your progress. It will be shown on your profile if you make it public.",
            value: false,
            onChanged: (v) {
              todo(context);
            },
          ),
        ),

        SizedBox(
          width: 250,
          child: ElevatedButton.icon(
            onPressed: () async {
              todo(context);
            },
            icon: const Icon(Icons.edit),
            label: Text("Manage Operators"),
          ),
        ),

        SizedBox(
          width: 250,
          child: ElevatedButton.icon(
            onPressed: () async {
              final confirm = await showConfirmPrompt(
                context,
                Text("Are you sure?"),
                Text(
                  "This will load the newest data from operators you have added.",
                ),
              );

              todo(context);
            },
            icon: const Icon(Icons.refresh),
            label: Text("Refresh Items"),
          ),
        ),
      ],
    );
  }
}
