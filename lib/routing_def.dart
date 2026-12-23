import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/checklist.dart';
import 'package:transportia/main.dart';
import 'package:transportia/routing.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/widgets/inputs/search_filtering/main_obj.dart';
import 'package:transportia/widgets/pages/edit/checklist.dart';
import 'package:transportia/widgets/pages/edit/model_bus.dart';
import 'package:transportia/widgets/pages/edit/model_bus_ownership.dart';
import 'package:transportia/widgets/pages/edit/tram_operator.dart';
import 'package:transportia/widgets/pages/edit/tram_type.dart';
import 'package:transportia/widgets/pages/favourites_page.dart';
import 'package:transportia/widgets/pages/forums/forums_page.dart';
import 'package:transportia/widgets/pages/object/livery_page.dart';
import 'package:transportia/widgets/pages/object/model_bus.dart';
import 'package:transportia/widgets/pages/object/train_operator_page.dart';
import 'package:transportia/widgets/pages/object/train_page.dart';
import 'package:transportia/widgets/pages/object/vehicle_type.dart';
import 'package:transportia/widgets/pages/register.dart';
import 'package:transportia/widgets/pages/search/all_search_page.dart';
import 'package:transportia/widgets/pages/search/bus_listings.dart';
import 'package:transportia/widgets/pages/object/photo.dart';
import 'package:transportia/widgets/pages/edit/tram.dart';
import 'package:transportia/widgets/pages/edit/vehicle.dart';
import 'package:transportia/widgets/pages/home.dart';
import 'package:transportia/widgets/pages/login.dart';
import 'package:transportia/widgets/pages/object/operator_page.dart';
import 'package:transportia/widgets/pages/search/model_bus_photo_search_page.dart';
import 'package:transportia/widgets/pages/search/model_buses.dart';
import 'package:transportia/widgets/pages/search/bus_photo_search_page.dart';
import 'package:transportia/widgets/pages/search/train_photo_search_page.dart';
import 'package:transportia/widgets/pages/search/tram_announcement_audios.dart';
import 'package:transportia/widgets/pages/search/tram_photo_search_page.dart';
import 'package:transportia/widgets/pages/service_checklist.dart';
import 'package:transportia/widgets/pages/service_checklists.dart';
import 'package:transportia/widgets/pages/settings.dart';
import 'package:transportia/widgets/pages/test.dart';
import 'package:transportia/widgets/pages/tools/tools.dart';
import 'package:transportia/widgets/pages/tools/tools_resources.dart';
import 'package:transportia/widgets/pages/tools/tools_tram_operators.dart';
import 'package:transportia/widgets/pages/tools/tools_tram_type.dart';
import 'package:transportia/widgets/pages/tools/tools_trams.dart';
import 'package:transportia/widgets/pages/search/trains.dart';
import 'package:transportia/widgets/pages/upload_page.dart';
import 'package:transportia/widgets/pages/object/user.dart';
import 'package:transportia/widgets/pages/object/vehicle_page.dart';
import 'package:transportia/widgets/pages/search/vehicle_search.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final transportiaRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      builder: (context, state, child) {
        return TransportiaShell(child: child);
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => HomePage()),
        GoRoute(path: '/settings', builder: (context, state) => SettingsPage()),

        GoRoute(path: '/search', builder: (context, state) => AllSearchPage()),
        GoRoute(
          path: '/upload',
          builder: (context, state) => FutureRoute(
            details: () async {
              final q = state.uri.queryParameters;
              return SearchFilters.fromQueryString(q);
            },
            build: (data) => UploadPage(filters: data),
          ),
        ),
        GoRoute(path: '/login', builder: (context, state) => LoginPage()),
        GoRoute(path: '/register', builder: (context, state) => RegisterPage()),
        GoRoute(path: '/tools', builder: (context, state) => ToolsPage()),
        GoRoute(
          path: '/tools/resources',
          builder: (context, state) => ToolResourcesPage(),
        ),
        GoRoute(
          path: '/tools/resources/trams',
          builder: (context, state) => ToolsTramPage(),
        ),
        GoRoute(
          path: '/tools/resources/tram-types',
          builder: (context, state) => ToolTramTypesPage(),
        ),
        GoRoute(
          path: '/tools/resources/tram-operators',
          builder: (context, state) => ToolTramOperatorsPage(),
        ),
        GoRoute(path: "/forums", builder: (context, state) => ForumsPage()),
        GoRoute(path: "/trams", builder: (context, state) => TrainSearchPage()),
        GoRoute(
          path: '/tram/:id',
          builder: (context, state) => FutureRoute(
            details: () => getTram(state.pathParameters['id']!),
            build: (data) => TramPage(vehicle: data!),
          ),
        ),
        // GoRoute(
        //   path: "/trams/create",
        //   builder: (context, state) => TramEditPage(),
        // ),
        // GoRoute(
        //   path: '/trams/:id/edit',
        //   builder: (context, state) => FutureRoute(
        //     details: () => getTram(state.pathParameters['id']!),
        //     build: (data) => TramEditPage(tram: data!),
        //   ),
        // ),
        // GoRoute(
        //   path: "/tram-types/create",
        //   builder: (context, state) => TramTypeEditPage(),
        // ),
        // GoRoute(
        //   path: "/tram-operators/create",
        //   builder: (context, state) => TramOperatorEditPage(),
        // ),
        GoRoute(
          path: '/tram-operator/:id',
          builder: (context, state) => FutureRoute(
            details: () => getTramOperator(state.pathParameters['id']!),
            build: (data) => TramOperatorPage(operator: data!),
          ),
        ),
        GoRoute(
          path: '/photos',
          builder: (context, state) => FutureRoute(
            details: () async {
              final q = state.uri.queryParameters;
              return SearchFilters.fromQueryString(q);
            },
            build: (data) => BusPhotoSearchPage(filters: data),
          ),
        ),
        GoRoute(
          path: '/tram-photos',
          builder: (context, state) {
            return TramPhotoSearchPage();
          },
        ),
        GoRoute(
          path: '/train-photos',
          builder: (context, state) {
            return TrainPhotoSearchPage();
          },
        ),
        GoRoute(
          path: '/tram-announcements',
          builder: (context, state) {
            return TramAnnouncementAudios();
          },
        ),
        GoRoute(
          path: '/user/:id',
          builder: (context, state) => FutureRoute(
            details: () => getUser(state.pathParameters['id']!),
            build: (data) => UserViewer(user: data!),
          ),
        ),
        GoRoute(
          path: '/vehicle/:id',
          builder: (context, state) => FutureRoute(
            details: () => getVehicle(state.pathParameters['id']!),
            build: (data) => VehiclePage(vehicle: data!),
          ),
        ),
        GoRoute(
          path: '/vehicle-type/:id',
          builder: (context, state) => FutureRoute(
            details: () => getVehicleType(state.pathParameters['id']!),
            build: (data) => VehicleTypePage(vehicleType: data!),
          ),
        ),
        GoRoute(
          path: '/livery/:id',
          builder: (context, state) => FutureRoute(
            details: () => getOptionalLivery(state.pathParameters['id']!),
            build: (data) => LiveryPage(livery: data!),
          ),
        ),
        GoRoute(
          path: '/vehicle/:id/edit',
          builder: (context, state) => FutureRoute(
            details: () => getVehicle(state.pathParameters['id']!),
            build: (data) => VehicleEditPage(vehicle: data!),
          ),
        ),
        GoRoute(
          path: '/photo/:id',
          builder: (context, state) => FutureRoute(
            details: () => getBusPhoto(state.pathParameters['id']!),
            build: (data) => BusPhotoViewer(photo: data!),
          ),
        ),
        GoRoute(
          path: '/vehicles',
          builder: (context, state) => FutureRoute(
            details: () async {
              final q = state.uri.queryParameters;
              return SearchFilters.fromQueryString(q);
            },
            build: (data) => VehicleSearchPage(filters: data),
          ),
        ),
        GoRoute(
          path: '/operator/:id',
          builder: (context, state) => FutureRoute(
            key: ValueKey(state.pathParameters['id']),
            details: () async {
              debugPrint("Test");
              //TODO: Fix this optional
              final operator = await getOptionalOperator(
                state.pathParameters['id'],
              );

              return (operator: operator);
            },
            build: (data) => OperatorPage(operator: data.operator!),
          ),
        ),
        GoRoute(
          path: '/model-bus-listings',
          builder: (context, state) => BusListingsPage(),
        ),
        GoRoute(
          path: '/model-buses',
          builder: (context, state) => ModelBusSearchPage(isOwnerships: false),
        ),
        GoRoute(path: "/test", builder: (context, state) => TestPage()),
        GoRoute(
          path: '/model-bus/:id',
          builder: (context, state) => FutureRoute(
            details: () => getModelBus(state.pathParameters['id']!),
            build: (data) => ModelBusPage(modelBuss: data!),
          ),
        ),
        GoRoute(
          path: '/model-bus-photos',
          builder: (context, state) => ModelBusPhotoSearchPage(),
        ),
        GoRoute(
          path: '/my-model-buses',
          builder: (context, state) => ModelBusSearchPage(isOwnerships: true),
        ),
        GoRoute(
          path: '/model-bus-ownerships/:id/edit',
          builder: (context, state) {
            return FutureRoute(
              details: () => getModelBusOwnership(
                state.pathParameters['id']!,
                context.read<CurrentUserStore>().user?.id ?? -1,
              ),
              build: (data) => ModelBusOwnershipEditPage(ownership: data!),
            );
          },
        ),
        GoRoute(
          path: '/model-buses/create',
          builder: (context, state) => ModelBusEditPage(),
        ),
        GoRoute(
          path: '/model-bus/:id/edit',
          builder: (context, state) => FutureRoute(
            details: () => getModelBus(state.pathParameters['id']!),
            build: (data) => ModelBusEditPage(modelBus: data!),
          ),
        ),
        GoRoute(
          path: '/checklists',
          builder: (context, state) => ServiceChecklists(),
        ),
        GoRoute(
          path: '/checklist/:id',
          builder: (context, state) => FutureRoute(
            details: () =>
                ApiChecklist.fetch(int.parse(state.pathParameters["id"]!)),
            build: (data) => ServiceChecklist(checklist: data),
          ),
        ),
        GoRoute(
          path: '/checklist/:id/edit',
          builder: (context, state) => FutureRoute(
            details: () =>
                ApiChecklist.fetch(int.parse(state.pathParameters["id"]!)),
            build: (data) => ChecklistEditPage(checklist: data),
          ),
        ),
        GoRoute(
          path: '/favourites',
          builder: (context, state) => FavouritesPageNew(),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page not found')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "This page has not been created yet or doesn't exist.\nCheck back soon!",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            state.uri.toString(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              context.go("/");
            },
            label: const Text("Home"),
            icon: const Icon(Icons.home),
          ),
        ],
      ),
    ),
  ),
);
