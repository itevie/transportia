import 'package:flutter/material.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';
import 'package:transportia/widgets/lists/train_list.dart';
import 'package:transportia/widgets/lists/train_list_rows.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class TrainSearchPage extends StatelessWidget {
  const TrainSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FullySearchPage<ApiTrain>(
      searchHint: "Search trains...",
      filters: [
        SearchFilter.trainClass,
        SearchFilter.trainOperator,
        SearchFilter.trainStatus,
        SearchFilter.trainType,
      ],
      initFilters: (filters) {
        filters.offset = 0;
      },
      queryPaginated: (filters) async {
        return await ApiTrain.search(
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          liveryId: filters.tramLivery?.id,
          classId: filters.tramClass?.id,
          operatorId: filters.trainOperator?.id,
          trainType: filters.trainType,
          status: filters.trainStatus,
          // trainType: ApiTrainType.tramLightRail,
          offset: filters.offset,
        );
      },
      results: (results) => Expanded(
        child: SingleChildScrollView(child: TrainList(vehicles: results)),
      ),
      resultsTable: (results) =>
          Expanded(child: TrainListRows(vehicles: results)),
    );
  }
}
