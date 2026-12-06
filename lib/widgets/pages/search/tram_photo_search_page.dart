import 'package:flutter/material.dart';

import 'package:transportia/api/photo.dart';
import 'package:transportia/api/tram_photo_details.dart';

import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';

import 'package:transportia/widgets/lists/photo_list.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class TramPhotoSearchPage extends StatelessWidget {
  final String? query;

  const TramPhotoSearchPage({super.key, this.query});

  @override
  Widget build(BuildContext context) {
    return FullySearchPage<ApiPhoto>(
      searchHint: "Search tram photos...",
      filters: [
        SearchFilter.train,
        SearchFilter.trainClass,
        SearchFilter.trainOperator,
        SearchFilter.vehicleMatched,
      ],
      initFilters: (filters) {
        filters.query = query;
      },
      orderByType: OrderByType.photo,
      queryPaginated: (filters) async {
        return await ApiTrainPhotoDetails.fetchAll(
          true,
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          tdVehicleId: filters.train?.id,
          tdOperatorId: filters.trainOperator?.id,
          tdClassId: filters.tramClass?.id,
          offset: filters.offset,
          unique: filters.unique,
          orderBy: filters.orderBy,
          tdHasMatchedVehicle: filters.vehicleMatched,
        );
      },
      results: (results) => Expanded(
        child: SingleChildScrollView(child: PhotoList(photos: results)),
      ),
    );
  }
}
