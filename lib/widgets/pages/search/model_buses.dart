import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/bt_livery.dart';
import 'package:transportia/api/bt_vehicle_type.dart';
import 'package:transportia/api/model_bus.dart';
import 'package:transportia/api/model_bus_ownership.dart';
import 'package:transportia/api/tx_operator.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';
import 'package:transportia/widgets/lists/model_bus_list.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class ModelBusSearchPage extends StatefulWidget {
  final ApiUser? user;
  final bool isNested;
  final bool isOwnerships;
  final bool dontManageUrl;

  const ModelBusSearchPage({
    super.key,
    required this.isOwnerships,
    this.user,
    this.isNested = false,
    this.dontManageUrl = false,
  });

  @override
  State<ModelBusSearchPage> createState() => _ModelBusSearchPageState();
}

class _ModelBusSearchPageState extends State<ModelBusSearchPage> {
  List<ApiModelBus> models = [];
  List<ApiModelBusOwnership> modelOwnerships = [];

  String? query;

  int currentOffset = 0;
  ApiTxOperator? operator;
  ApiBtVehicleType? vehicleType;
  ApiBtLivery? livery;
  String? manufacturer;
  late TextEditingController scale;

  void addPostLoad() async {}

  @override
  Widget build(BuildContext context) {
    final user = widget.user ?? context.read<CurrentUserStore>().user;

    if (user == null) {
      return Center(child: Text("For some reason, the user was null!"));
    }

    return FullySearchPage(
      searchHint: widget.isOwnerships
          ? "Search your model buses..."
          : "Search model buses...",
      filters: [
        SearchFilter.vehicleType,
        SearchFilter.livery,
        SearchFilter.operator,
      ],
      isNested: widget.isNested,
      queryPaginated: (filters) async {
        final models = await ApiModelBus.search(
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          vehicleTypeLink: filters.vehicleType?.id,
          liveryLink: filters.livery?.id,
          operatorLink: filters.operator?.id,
          offset: filters.offset,
        );

        final ownerships = await ApiModelBusOwnership.search(
          search: query,
          offset: filters.offset,
          userId: user.id,
        );

        if (widget.isOwnerships) {
          return ownerships.copyWith(
            items: ownerships.items
                .map(
                  (x) => ModelBusWithOwnership(model: x.modelBus, ownership: x),
                )
                .toList(),
          );
        } else {
          return models.copyWith(
            items: models.items.map((x) {
              return ModelBusWithOwnership(model: x, ownership: null);
            }).toList(),
          );
        }
      },
      createCallback: () {
        context.go("/model-buses/create");
      },
      dontManageUrl: widget.dontManageUrl,
      results: (results) => Expanded(
        child: SingleChildScrollView(child: ModelBusList(modelBuses: results)),
      ),
    );

    // return SearchPage(
    //   searchHint: "Search model buses..",
    //   onSearch: (v) {
    //     setState(() {
    //       query = v;
    //     });

    //     addPostLoad();
    //   },
    //   filters: [
    //     InputSelectionField<String>(
    //       label: "Manufacturer",
    //       value: manufacturer,
    //       onSearch: showModelBusManufacturerPrompt,
    //       displayValue: (value) => value,
    //       onChanged: (value) {
    //         setState(() {
    //           manufacturer = value;
    //           currentOffset = 0;
    //         });

    //         addPostLoad();
    //       },
    //     ),

    //     InputSelectionField<ApiBtLivery>(
    //       label: "Livery",
    //       value: livery,
    //       onSearch: showLiverySearchPrompt,
    //       displayValue: (value) => value.name,
    //       onChanged: (value) {
    //         setState(() {
    //           livery = value;
    //           currentOffset = 0;
    //         });

    //         addPostLoad();
    //       },
    //     ),

    //     InputSelectionField<ApiBtVehicleType>(
    //       label: "Vehicle Type",
    //       value: vehicleType,
    //       onSearch: showVehicleTypeSearchPrompt,
    //       displayValue: (value) => value.name,
    //       onChanged: (value) {
    //         setState(() {
    //           vehicleType = value;
    //           currentOffset = 0;
    //         });

    //         addPostLoad();
    //       },
    //     ),

    //     InputSelectionField<ApiTxOperator>(
    //       label: "Operator",
    //       value: operator,
    //       onSearch: showOperatorSearchPrompt,
    //       displayValue: (value) => value.displayName,
    //       onChanged: (value) {
    //         setState(() {
    //           operator = value;
    //           currentOffset = 0;
    //         });

    //         addPostLoad();
    //       },
    //     ),

    //     Row(
    //       children: [
    //         Text("1 : "),
    //         Expanded(
    //           child: InputTextField(
    //             label: "Scale",
    //             controller: scale,
    //             onChanged: (value) => {setState(() {})},
    //           ),
    //         ),
    //       ],
    //     ),
    //   ],
    //   onClear: () {},
    //   createCallback: () {
    //     context.go("/model-buses/create");
    //   },
    //   results: () => Expanded(
    //     child: SingleChildScrollView(
    //       child: ModelBusList(
    //         modelBuses: widget.isOwnerships
    //             ? modelOwnerships.map((x) => x.modelBus!).toList()
    //             : models,
    //         ownerships: modelOwnerships,
    //       ),
    //     ),
    //   ),
    //   resultsTable: () => Expanded(child: ModelBusListRows(vehicles: models)),
    // );
  }
}
