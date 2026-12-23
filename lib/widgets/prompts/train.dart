import 'package:flutter/material.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/widgets/prompts/generic_search.dart';

Future<ApiTrain?> showTrainSearchPrompt({required BuildContext context}) async {
  final value = await showSearchPrompt<ApiTrain>(
    title: "Search Trains",
    context: context,
    search: (q) async {
      var results = await ApiTrain.search(search: q);
      return results.items;
    },
    widgetBuilder: (type) => Text(type.displayName),
  );

  return value;
}
