import 'package:flutter/material.dart';

import 'package:transportia/api/bus_photo_details.dart';
import 'package:transportia/api/photo.dart';

import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';
import 'package:transportia/widgets/inputs/search_filtering/main_obj.dart';

import 'package:transportia/widgets/lists/photo_list.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class BusPhotoSearchPage extends StatelessWidget {
  final SearchFilters? filters;
  final bool isNested;

  const BusPhotoSearchPage({super.key, this.isNested = false, this.filters});

  @override
  Widget build(BuildContext context) {
    return FullySearchPage<ApiPhoto>(
      searchHint: "Search bus photos...",
      filters: [
        SearchFilter.livery,
        SearchFilter.vehicleType,
        SearchFilter.vehicle,
        SearchFilter.route,
        SearchFilter.operator,
        SearchFilter.author,
        SearchFilter.vehicleMatched,
        SearchFilter.photoUnique,
      ],
      prefilFilters: filters,
      orderByType: OrderByType.photo,
      queryPaginated: (filters) async {
        return await ApiBusPhotoDetails.fetchAll(
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          bdLiveryId: filters.livery?.id,
          bdVehicleTypeId: filters.vehicleType?.id,
          authorId: filters.author?.id,
          bdVehicleId: filters.vehicle?.id,
          bdHasMatchedVehicle: filters.vehicleMatched,
          bdRoute: filters.route?.txId.toString(),
          bdOperatorId: filters.operator?.nationalCode,
          offset: filters.offset,
          unique: filters.unique,
          orderBy: filters.orderBy,
        );
      },
      isNested: isNested,
      nestedExternalLink: (query) => "/photos?$query",
      results: (results) => Expanded(
        child: SingleChildScrollView(child: PhotoList(photos: results)),
      ),
    );
  }
}
