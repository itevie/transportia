import 'package:flutter/material.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/api/user_stats.dart';
import 'package:transportia/widgets/inputs/search_filtering/main_obj.dart';
import 'package:transportia/widgets/pages/favourites_page.dart';
import 'package:transportia/widgets/pages/search/model_buses.dart';
import 'package:transportia/widgets/pages/search/photo_search_page.dart';
import 'package:transportia/widgets/util/tab_bar.dart';

Widget userTabs(
  BuildContext context, {
  required ApiUser user,
  required List<ApiPhoto> photos,
  ApiUserStats? stats,
  ApiUser? currentUser,
}) => Expanded(
  child: AppTabController(
    tabs: [
      AppTab(
        id: "photos",
        name: "Photos (${stats?.photoCount ?? photos.length})",
        icon: Icons.photo,
        child: PhotoSearchPage(
          filters: SearchFilters(author: user),
          isNested: true,
          dontManageUrl: true,
        ),
      ),
      if (stats != null &&
          stats.modelBusOwnershipCount > 0 &&
          (user.publicModels || currentUser?.id == user.id))
        AppTab(
          id: "owned_models",
          name: "Owned Models (${stats.modelBusOwnershipCount})",
          icon: Icons.directions_bus,
          child: ModelBusSearchPage(
            isNested: true,
            isOwnerships: true,
            user: user,
            dontManageUrl: true,
          ),
        ),
      if (stats != null &&
          stats.favouriteCount > 0 &&
          (user.publicFavourites || currentUser?.id == user.id))
        AppTab(
          id: "favourites",
          name: "Favourites (${stats.favouriteCount})",
          icon: Icons.favorite,
          child: FavouritesPageNew(isNested: true, user: user),
        ),
    ],
  ),
);
