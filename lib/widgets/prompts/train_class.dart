import 'package:flutter/material.dart';
import 'package:transportia/api/train_class.dart';
import 'package:transportia/widgets/prompts/generic_search.dart';

Future<ApiTrainClass?> showTrainClassSearchPrompt({
  required BuildContext context,
}) async {
  final value = await showSearchPrompt<ApiTrainClass>(
    title: "Search Train Classes",
    context: context,
    search: (q) async {
      var results = await ApiTrainClass.search(q);
      return results;
    },
    widgetBuilder: (type) => Text(type.name),
  );

  return value;
}
