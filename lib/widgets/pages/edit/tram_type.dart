// import 'package:dawn_ui_flutter/prompts/prompts.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:transportia/api/train_class.dart';
// import 'package:transportia/main.dart';
// import 'package:transportia/widgets/inputs/search_field_text.dart';
// import 'package:transportia/widgets/object/small/tram_type.dart';
// import 'package:transportia/widgets/util/edit_object.dart';
// import 'package:transportia/widgets/util/toasts.dart';

// class TramTypeEditPage extends StatefulWidget {
//   final ApiTrainClass? tram;

//   const TramTypeEditPage({super.key, this.tram});

//   @override
//   State<TramTypeEditPage> createState() => _TramTypeEditPageState();
// }

// class _TramTypeEditPageState extends State<TramTypeEditPage> {
//   ApiTrainClass? tram;

//   late TextEditingController tramType;

//   @override
//   void initState() {
//     super.initState();

//     tram = widget.tram;
//     tramType = TextEditingController(text: tram?.name);
//   }

//   ApiTrainClass make() {
//     if (tram == null) {
//       return ApiTrainClass(id: 0, name: tramType.text);
//     }
//     return ApiTrainClass(id: tram!.id, name: tramType.text);
//   }

//   void save() async {
//     if (tramType.text.isEmpty) {
//       return showErrorPrompt(
//         context,
//         "You need to put something in the model name box!",
//       );
//     }

//     if (tram == null) {
//       await ApiTrainClass.create(name: tramType.text);

//       // ignore: use_build_context_synchronously
//       showSuccessToast(context, "Tram type ${tramType.text} created!");
//     } else {
//       await tram!.updateType(name: tramType.text);

//       // ignore: use_build_context_synchronously
//       showSuccessToast(context, "Tram type updated!");
//     }

//     if (lastUri != null) context.go(lastUri!);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return EditObjectPage(
//       onSave: () async {
//         save();
//       },
//       title: widget.tram == null ? "Create Tram Type" : "Edit Tram Type",
//       options: [
//         SizedBox(
//           width: 250,
//           child: InputTextField(
//             label: "Model Name",
//             controller: tramType,
//             onChanged: (value) => {setState(() {})},
//           ),
//         ),
//       ],
//       child: TramTypeView(tramType: make()),
//     );
//   }
// }
