import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/model_bus.dart';
import 'package:transportia/widgets/prompts/generic_search.dart';

Future<ApiModelBus?> showModelBusSearchPrompt({
  required BuildContext context,
}) async {
  final value = await showSearchPrompt<ApiModelBus>(
    title: "Search Model Buses",
    context: context,
    search: (q) async {
      var results = await ApiModelBus.search(search: q);
      return results.items;
    },
    widgetBuilder: (type) => Text(type.displayName),
    addNew: () {
      context.pop();
      context.go("/model-buses/create");
    },
  );

  return value;
}
