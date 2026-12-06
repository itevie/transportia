import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/api.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/api/user_stats.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/util/mobile.dart';
import 'package:transportia/widgets/pages/favourites_page.dart';
import 'package:transportia/widgets/pages/not_implemented.dart';
import 'package:transportia/widgets/pages/object/user_shell/tab.dart';
import 'package:transportia/widgets/pages/search/model_bus_ownership.dart';
import 'package:transportia/widgets/pages/search/model_buses.dart';
import 'package:transportia/widgets/util/icon_with_text.dart';
import 'package:transportia/widgets/lists/photo_list.dart';
import 'package:transportia/widgets/profile_picture.dart';
import 'package:transportia/widgets/util/sub_text.dart';
import 'package:transportia/widgets/util/tab_bar.dart';

class UserViewer extends StatefulWidget {
  final ApiUser user;
  const UserViewer({super.key, required this.user});

  @override
  State<UserViewer> createState() => _UserViewerState();
}

class _UserViewerState extends State<UserViewer> {
  late ApiUser user;
  ApiUserStats? stats;
  List<ApiPhoto> photos = [];

  late TextEditingController usernameController;
  late TextEditingController displayNameController;
  late TextEditingController bioController;

  bool isEditinng = false;

  @override
  void initState() {
    super.initState();

    user = widget.user;

    bioController = TextEditingController();
    displayNameController = TextEditingController();
    usernameController = TextEditingController();

    bioController.addListener(() {
      setState(() {});
    });

    displayNameController.addListener(() {
      setState(() {});
    });

    usernameController.addListener(() {
      setState(() {});
    });

    load();
  }

  void load() async {
    final userPhotos = await ApiPhoto.fetchAll(authorId: widget.user.id);
    final loadedStats = await user.getStats();

    setState(() {
      photos = userPhotos.items;
      stats = loadedStats;
    });
  }

  void startEditing() {
    setState(() {
      bioController.text = user.bio ?? "";
      displayNameController.text = user.displayName ?? "";
      usernameController.text = user.username;
      isEditinng = true;
    });
  }

  void save() async {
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

    setState(() {
      user = newUser!;
      isEditinng = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<CurrentUserStore>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: EdgeInsetsGeometry.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProfilePicture(
                      url: user.pfp,
                      usage: isMobile(context)
                          ? ProfilePictureUsage.userProfileMobile
                          : ProfilePictureUsage.userProfile,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName ?? user.username,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                        if (user.displayName != null) SubText(user.username),
                      ],
                    ),
                  ],
                ),
                if (user.bio != null && user.bio!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SubText(user.bio!),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        userTabs(
          context,
          user: user,
          currentUser: currentUser.user,
          stats: stats,
          photos: photos,
        ),
      ],
    );
  }
}
