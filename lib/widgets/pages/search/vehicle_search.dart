import 'package:flutter/material.dart';
import 'package:transportia/api/bt_vehicle.dart';
import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';
import 'package:transportia/widgets/inputs/search_filtering/main_obj.dart';
import 'package:transportia/widgets/lists/vehicle_list.dart';
import 'package:transportia/widgets/lists/vehicle_list_rows.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class VehicleSearchPage extends StatelessWidget {
  final SearchFilters? filters;
  final bool dontManageUrl;

  final bool isNested;

  const VehicleSearchPage({
    super.key,
    this.filters,
    this.isNested = false,
    this.dontManageUrl = false,
  });

  @override
  Widget build(BuildContext context) {
    return FullySearchPage<ApiBtVehicle>(
      searchHint: "Search by fleet or reg...",
      filters: [
        SearchFilter.livery,
        SearchFilter.vehicleType,
        SearchFilter.operator,
        SearchFilter.vehicle,
        SearchFilter.electric,
        SearchFilter.doubleDecker,
        SearchFilter.coach,
        SearchFilter.openTop,
        SearchFilter.demonstrator,
        SearchFilter.trainingVehicle,
        SearchFilter.withdrawn,
        SearchFilter.hasImage,
        SearchFilter.vehicleMatched,
        SearchFilter.vehicleUnique,
      ],
      prefilFilters: filters,
      queryPaginated: (filters) async {
        return await ApiBtVehicle.search(
          liveryId: filters.livery?.id,
          vehicleTypeId: filters.vehicleType?.id,
          withdrawn: filters.withdrawn,
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          operatorId: filters.operator?.nationalCode,
          electric: filters.electric,
          coach: filters.coach,
          doubleDecker: filters.doubleDecker,
          demonstrator: filters.demonstrator,
          openTop: filters.openTop,
          trainingVehicle: filters.trainingVehicle,
          hasImage: filters.hasImage,
          offset: filters.offset,
          unique: filters.unique,
        );
      },
      isNested: isNested,
      nestedExternalLink: (query) => "/vehicles?$query",
      dontManageUrl: dontManageUrl,
      results: (results) => Expanded(
        child: SingleChildScrollView(child: VehicleList(vehicles: results)),
      ),
      resultsTable: (results) =>
          Expanded(child: VehicleListRows(vehicles: results)),
    );
  }
}
