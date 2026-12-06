import 'package:flutter/material.dart';

import 'package:transportia/api/model_bus_photo_details.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';

import 'package:transportia/widgets/lists/photo_list.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class ModelBusPhotoSearchPage extends StatelessWidget {
  final String? query;

  const ModelBusPhotoSearchPage({super.key, this.query});

  @override
  Widget build(BuildContext context) {
    return FullySearchPage<ApiPhoto>(
      searchHint: "Search model bus photos...",
      filters: [
        SearchFilter.vehicleType,
        SearchFilter.livery,
        SearchFilter.operator,
        SearchFilter.route,
        SearchFilter.photoUnique,
      ],
      initFilters: (filters) {
        filters.query = query;
      },
      orderByType: OrderByType.photo,
      queryPaginated: (filters) async {
        return await ApiModelBusPhotoDetails.fetchAll(
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          mbdOperator: filters.operator?.id.toString(),
          mbdLivery: filters.livery?.id.toString(),
          mbdRouteNumber: filters.route?.name,
          mbdVehicleType: filters.vehicleType?.id.toString(),
          orderBy: filters.orderBy,
          unique: filters.unique,
          offset: filters.offset,
        );
      },
      results: (results) => Expanded(
        child: SingleChildScrollView(child: PhotoList(photos: results)),
      ),
    );
  }
}
