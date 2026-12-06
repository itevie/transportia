import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:transportia/sidebar_entries.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/stores/mobile_navbar.dart';
import 'package:transportia/widgets/profile_picture.dart';
import 'package:transportia/widgets/shell/drawer.dart';
import 'package:transportia/widgets/shell/util.dart';
import 'package:transportia/widgets/util/page_container.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class MobileTransportiaShell extends StatelessWidget {
  const MobileTransportiaShell({super.key, required this.child});

  final Widget child;

  static const _bottomDestinations = [
    _MobileDestination(
      label: 'Home',
      path: '/',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _MobileDestination(
      label: 'Photos',
      path: '/photos',
      icon: Icons.photo_outlined,
      selectedIcon: Icons.photo,
    ),
    _MobileDestination(
      label: 'Search',
      path: '/search',
      icon: Icons.search,
      selectedIcon: Icons.search,
    ),
    _MobileDestination(
      label: 'Favourites',
      path: '/favourites',
      icon: Icons.favorite,
      selectedIcon: Icons.tram,
    ),
  ];

  int _getSelectedIndex(String path, List<SidebarEntry> destinations) {
    final basePath = getBasePath(path);

    final index = destinations.indexWhere(
      (destination) => destination.location == basePath,
    );

    return index < 0 ? 0 : index;
  }

  void _goTo(BuildContext context, String path) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<CurrentUserStore>();
    final currentPath = GoRouterState.of(context).uri.path;
    final basePath = getBasePath(currentPath);

    //  paddedPaths.contains(basePath);

    final mobileNavbar = context.watch<MobileSidebarStore>().entries;
    final topbarEntries = context.watch<MobileSidebarStore>().topBarEntries;
    final selectedIndex = _getSelectedIndex(currentPath, mobileNavbar);
    final sidebarEntries = getSidebarEntries();

    Widget makeSideBar(IconData icon, String label, String goTo) {
      return ListTile(
        leading: Icon(icon),
        title: Text(label),
        selected: basePath == goTo,
        onTap: () => _goTo(context, goTo),
      );
    }

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          ...topbarEntries.map((x) => x.renderButton(context)),
          // IconButton(
          //   tooltip: 'Notifications',
          //   onPressed: user.loggedIn ? () {} : null,
          //   icon: const Icon(Icons.notifications_outlined),
          // ),
          // if (user.loggedIn)
          //   IconButton(
          //     tooltip: 'Upload photo',
          //     onPressed: () => context.go('/upload'),
          //     icon: const Icon(Icons.upload_outlined),
          //   ),
          IconButton(
            tooltip: user.loggedIn ? 'Your profile' : 'Log in',
            onPressed: () {
              if (user.loggedIn) {
                context.go('/user/${user.user!.id}');
              } else {
                context.go('/login');
              }
            },
            icon: user.loggedIn
                ? ProfilePicture(
                    url: user.user?.pfp,
                    usage: ProfilePictureUsage.tiny,
                  )
                : const Icon(Icons.account_circle_outlined),
          ),
          // const SizedBox(width: 4),
        ],
      ),

      drawer: Drawer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 40, 16, 16),
                    child: Text(
                      'Transportia',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...sidebarEntries.map(
                    (x) => x.renderDrawer(
                      context,
                      // callback: isMobile(context)
                      //     ? () => Navigator.pop(context)
                      //     : null,
                    ),
                  ),
                  // makeSideBar(Icons.home, 'Home', '/'),
                  // makeSideBar(Icons.forum, 'Forum', '/forums'),
                  // Divider(),
                  // makeSideBar(Icons.photo, 'Bus Photos', '/photos'),
                  // makeSideBar(
                  //   Icons.directions_bus,
                  //   'Bus Search',
                  //   '/vehicles',
                  // ),
                  // Divider(),
                  // makeSideBar(Icons.tram, 'Tram Photos', '/tram-photos'),
                  // makeSideBar(Icons.tram, 'Tram Search', '/trams'),
                  // makeSideBar(
                  //   Icons.campaign,
                  //   'Tram Announcements',
                  //   '/tram-announcements',
                  // ),
                  // Divider(),
                  // makeSideBar(
                  //   Icons.directions_bus,
                  //   'Model Bus Photos',
                  //   '/model-bus-photos',
                  // ),
                  // makeSideBar(
                  //   Icons.directions_bus,
                  //   'Model Directory',
                  //   '/model-buses',
                  // ),
                  // if (user.loggedIn)
                  //   makeSideBar(
                  //     Icons.directions_bus,
                  //     'My Models',
                  //     '/my-model-buses',
                  //   ),
                  // makeSideBar(
                  //   Icons.directions_bus,
                  //   'Model Listings',
                  //   '/model-bus-listings',
                  // ),
                ],
              ),
            ),
            if (user.loggedIn) ...[
              Padding(
                padding: EdgeInsetsGeometry.only(left: 16),
                child: SubText("You"),
              ),
              makeSideBar(Icons.route, 'Checklists', '/checklists'),
              makeSideBar(Icons.favorite, 'Favourites', '/favourites'),
              makeSideBar(Icons.settings, 'Settings', '/settings'),
            ],
          ],
        ),
      ),

      body: child,

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          context.go(mobileNavbar[index].location);
        },
        destinations: [
          for (final destination in mobileNavbar)
            destination.renderNavigationDestination(context),
        ],
      ),
    );
  }
}

class _MobileDestination {
  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;

  const _MobileDestination({
    required this.label,
    required this.path,
    required this.icon,
    required this.selectedIcon,
  });
}
