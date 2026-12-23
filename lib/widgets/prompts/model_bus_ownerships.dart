import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/model_bus_ownership.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/widgets/prompts/generic_search.dart';
import 'package:transportia/widgets/util/toasts.dart';

Future<ApiModelBusOwnership?> showModelBusOwnershipSearchPrompt({
  required BuildContext context,
}) async {
  final user = context.read<CurrentUserStore>().user;

  if (user == null) {
    showErrorToast(
      context,
      "Error!",
      "Could not show prompt as you are not logged in!",
    );
    return null;
  }

  final value = await showSearchPrompt<ApiModelBusOwnership>(
    title: "Search Model Ownerships",
    context: context,
    search: (q) async {
      var results = await ApiModelBusOwnership.search(
        search: q,
        userId: user.id,
      );
      return results.items;
    },
    preSearch: true,
    widgetBuilder: (type) => Text(type.displayNameLong),
  );
  return value;
}
