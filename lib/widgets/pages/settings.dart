import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/util/mobile.dart';
import 'package:transportia/widgets/pages/settings_pages/shortcuts.dart';
import 'package:transportia/widgets/pages/settings_pages/developer.dart';
import 'package:transportia/widgets/pages/settings_pages/mobile_navbar.dart';
import 'package:transportia/widgets/pages/settings_pages/privacy.dart';
import 'package:transportia/widgets/pages/settings_pages/profile.dart';
import 'package:transportia/widgets/pages/settings_pages/sidebar.dart';
import 'package:transportia/widgets/pages/settings_pages/topbar_settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

enum SettingsPageType {
  account("Account"),
  profile("Profile"),
  shortcuts("Shortcuts"),
  privacy("Privacy"),
  sidebar("Sidebar"),
  mobileNavbar("Mobile Navbar"),
  topbar("Top Bar"),
  appearance("Appearance"),
  copyright("Your Copyright"),
  developer("Developer"),
  logout("Logout"),
  notifications("Notifications");

  const SettingsPageType(this.name);

  final String name;
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsPageType page = SettingsPageType.account;
  bool mobileDrawerShown = true;

  Widget makeSideBar(IconData icon, SettingsPageType id, String label) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: page == id,
      onTap: () {
        setState(() {
          if (isMobile(context) && mobileDrawerShown) {
            mobileDrawerShown = false;
          }
          page = id;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<CurrentUserStore>().user!;

    final sideBar = ListView(
      children: [
        makeSideBar(Icons.person, SettingsPageType.account, "Account"),
        makeSideBar(Icons.person, SettingsPageType.profile, "Profile"),
        makeSideBar(Icons.privacy_tip, SettingsPageType.privacy, "Privacy"),
        Divider(),
        makeSideBar(Icons.palette, SettingsPageType.appearance, "Appearance"),
        makeSideBar(Icons.keyboard, SettingsPageType.shortcuts, "Shortcuts"),
        Divider(),

        makeSideBar(Icons.view_sidebar, SettingsPageType.sidebar, "Sidebar"),
        makeSideBar(Icons.web_asset, SettingsPageType.topbar, "Top Bar"),
        makeSideBar(
          Icons.phone_android,
          SettingsPageType.mobileNavbar,
          "Mobile Navbar",
        ),
        Divider(),
        makeSideBar(
          Icons.notifications,
          SettingsPageType.notifications,
          "Notifications",
        ),
        makeSideBar(
          Icons.copyright,
          SettingsPageType.copyright,
          "Your Copyright",
        ),
        Divider(),
        makeSideBar(
          Icons.developer_board,
          SettingsPageType.developer,
          "Developer",
        ),
        Divider(),
        makeSideBar(Icons.logout, SettingsPageType.logout, "Logout"),
      ],
    );

    final main = Padding(
      padding: EdgeInsetsGeometry.all(8),
      child: switch (page) {
        SettingsPageType.developer => DeveloperSettingsPage(),
        SettingsPageType.profile => ProfileSettingsPage(user: user),
        SettingsPageType.sidebar => SidebarSettingsPage(),
        SettingsPageType.shortcuts => ShortcutsSettingsPage(user: user),
        SettingsPageType.mobileNavbar => MobileSidebarSettings(),
        SettingsPageType.topbar => TopBarSettings(),
        SettingsPageType.privacy => PrivacySettingsPage(user: user),
        SettingsPageType.logout => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Are you sure you want to logout?"),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  final currentUser = context.read<CurrentUserStore>();

                  await currentUser.logout();
                  context.go("/");
                },
                label: Text("Logout"),
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
        ),
        _ => Center(child: Text("No settings page for $page")),
      },
    );

    if (isMobile(context)) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    mobileDrawerShown ? "Settings" : "Settings > ${page.name}",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      mobileDrawerShown = !mobileDrawerShown;
                    });
                  },
                  icon: mobileDrawerShown
                      ? const Icon(Icons.close)
                      : const Icon(Icons.menu),
                ),
              ],
            ),
          ),
          Expanded(child: mobileDrawerShown ? sideBar : main),
        ],
      );
    }

    return Row(
      children: [
        SizedBox(width: 250, child: sideBar),
        const VerticalDivider(width: 1),
        Expanded(child: main),
      ],
    );
  }
}
