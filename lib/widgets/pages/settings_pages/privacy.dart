import 'package:dawn_ui_flutter/util.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/api.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/util/prefs.dart';
import 'package:transportia/widgets/inputs/card_input.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class PrivacySettingsPage extends StatefulWidget {
  final ApiUser user;
  const PrivacySettingsPage({super.key, required this.user});

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  late ApiUser user;
  bool publicFavourites = false;
  bool publicModels = false;

  @override
  void initState() {
    super.initState();

    user = widget.user;
    publicFavourites = widget.user.publicFavourites;
    publicModels = widget.user.publicModels;
  }

  void load() async {
    final loaded = await ApiUser.me();
    context.read<CurrentUserStore>().set(loaded);

    setState(() {
      user = loaded;
      publicFavourites = loaded.publicFavourites;
      publicModels = loaded.publicModels;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CardInput(
          label: Text("Public Favourites"),
          description: "Allow others to see your favourites on your profile.",
          icon: Icons.favorite,
          input: Checkbox(
            value: publicFavourites,
            onChanged: (v) async {
              await user.update(publicFavourites: v);
              load();
            },
          ),
        ),
        CardInput(
          label: Text("Public Model Buses"),
          description: "Allow others to see your model buses on your profile.",
          icon: Icons.directions_bus,
          input: Checkbox(
            value: publicModels,
            onChanged: (v) async {
              await user.update(publicModels: v);
              load();
            },
          ),
        ),
        CardInput(
          label: Text("Photo Location"),
          description:
              "Keep photo exif location data on photos. Enabling is not retroactive, disabling removes location from all photos.",
          icon: Icons.location_on,
          input: Checkbox(value: false, onChanged: (v) {}),
        ),
      ],
    );
  }
}
