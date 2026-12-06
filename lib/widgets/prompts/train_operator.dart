import 'package:flutter/material.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/widgets/prompts/generic_search.dart';

Future<ApiTrainOperator?> showTrainOperatorSearchPrompt({
  required BuildContext context,
}) async {
  final value = await showSearchPrompt<ApiTrainOperator>(
    title: "Search Train Operators",
    context: context,
    search: (q) async {
      var results = await ApiTrainOperator.search(q);
      return results;
    },
    widgetBuilder: (operator) => Text(operator.name),
  );

  return value;
}
