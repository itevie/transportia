import 'package:dawn_ui_flutter/util.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/widgets/inputs/card_input.dart';

class ShortcutsSettingsPage extends StatefulWidget {
  final ApiUser user;
  const ShortcutsSettingsPage({super.key, required this.user});

  @override
  State<ShortcutsSettingsPage> createState() => _ShortcutsSettingsPageState();
}

class _ShortcutsSettingsPageState extends State<ShortcutsSettingsPage> {
  late ApiUser user;
  bool shortcutFlyouts = false;
  bool enableShortcuts = false;

  @override
  void initState() {
    super.initState();

    user = widget.user;
    shortcutFlyouts = widget.user.publicFavourites;
    enableShortcuts = widget.user.publicModels;
  }

  void load() async {
    final loaded = await ApiUser.me();
    context.read<CurrentUserStore>().set(loaded);

    setState(() {
      user = loaded;
      shortcutFlyouts = loaded.publicFavourites;
      enableShortcuts = loaded.publicModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CardInput(
          label: Text("Enable Shortcuts"),
          description:
              "Shortcuts allow you to quickly do things, for example 'e' for edit photo, 'v' for selecting the vehicle on a photo's bus details.",
          icon: Icons.keyboard,
          input: Checkbox(
            value: enableShortcuts,
            onChanged: (v) async {
              await user.update(publicModels: v);
              load();
            },
          ),
        ),
        CardInput(
          label: Text("Show Shortcut Tooltips"),
          description:
              "If a tooltip explaining the shortcut should show up when hovering over a button.",
          icon: Icons.help,
          input: Checkbox(
            value: shortcutFlyouts,
            onChanged: (v) async {
              await user.update(publicFavourites: v);
              load();
            },
          ),
        ),
      ],
    );
  }
}
