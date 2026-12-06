import 'package:dawn_ui_flutter/util.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/api.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/util/images.dart';
import 'package:transportia/util/prefs.dart';
import 'package:transportia/widgets/inputs/card_input.dart';
import 'package:transportia/widgets/profile_picture.dart';
import 'package:transportia/widgets/prompts/progress.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class ProfileSettingsPage extends StatefulWidget {
  final ApiUser user;
  const ProfileSettingsPage({super.key, required this.user});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  late ApiUser user;

  late TextEditingController usernameController;
  late TextEditingController displayNameController;
  late TextEditingController bioController;

  bool isEditing = false;

  @override
  void initState() {
    super.initState();

    user = widget.user;

    bioController = TextEditingController(text: user.bio);
    displayNameController = TextEditingController(text: user.displayName);
    usernameController = TextEditingController(text: user.username);

    load();
  }

  void load() async {
    final loaded = await ApiUser.me();
    context.read<CurrentUserStore>().set(loaded);

    setState(() {
      user = loaded;
    });
  }

  void save() async {
    print(displayNameController.text);
    await user.update(
      username: usernameController.text,
      displayName: PatchField.set(
        displayNameController.text.isEmpty ? null : displayNameController.text,
      ),
      bio: PatchField.set(
        bioController.text.isEmpty ? null : bioController.text,
      ),
    );

    final newUser = await ApiUser.get(user.id);
    context.read<CurrentUserStore>().set(newUser!);

    setState(() {
      user = newUser;
      isEditing = false;
    });
  }

  void startEditing() {
    setState(() {
      bioController.text = user.bio ?? "";
      displayNameController.text = user.displayName ?? "";
      usernameController.text = user.username;
      isEditing = true;
    });
  }

  void editPfp() async {
    var image = await pickImage();

    if (image == null) return;

    await showLoadingPrompt(
      context,
      (onProgress) => user.uploadProfilePicture(image, onProgress: onProgress),
      title: const Text("Uploading Profile Picture"),
      message: const Text(
        "Please wait while your profile picture is being uploaded",
      ),
    );

    final newUser = await ApiUser.get(user.id);
    context.read<CurrentUserStore>().set(newUser!);

    setState(() {
      user = newUser;
    });
  }

  @override
  Widget build(BuildContext context) {
    print(user.profilePicture);
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () {
            if (isEditing) {
              save();
            } else {
              setState(() {
                isEditing = !isEditing;
              });
            }
          },
          label: Text(isEditing ? "Save" : "Edit"),
          icon: Icon(isEditing ? Icons.save : Icons.edit),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: !isEditing
              ? null
              : () {
                  editPfp();
                },
          child: Stack(
            children: [
              ProfilePicture(
                url: user.pfp,
                usage: ProfilePictureUsage.userProfile,
              ),
              if (isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Material(
                    color: Theme.of(context).colorScheme.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () {},
                      customBorder: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.edit,
                          size: 16,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        TextField(
          controller: usernameController,
          enabled: isEditing,
          decoration: InputDecoration(labelText: "Username"),
        ),
        TextField(
          controller: displayNameController,
          enabled: isEditing,
          decoration: InputDecoration(labelText: "Display Name"),
        ),
        TextField(
          controller: bioController,
          enabled: isEditing,
          maxLines: 3,
          decoration: InputDecoration(labelText: "Bio"),
        ),
      ],
    );
  }
}
