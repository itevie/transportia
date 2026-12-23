import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/comment.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/api/train_livery.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/api/tram_photo_details.dart';
import 'package:transportia/widgets/lists/photo_list.dart';
import 'package:transportia/widgets/util/sub_text.dart';
import 'package:transportia/widgets/util/tab_bar.dart';

class TramOperatorPage extends StatefulWidget {
  final ApiTrainOperator operator;
  const TramOperatorPage({super.key, required this.operator});

  @override
  State<TramOperatorPage> createState() => _TramOperatorPageState();
}

class _TramOperatorPageState extends State<TramOperatorPage> {
  // List<ApiTxLine> lines = [];
  List<ApiTrain> vehicles = [];
  List<ApiTrainLivery> liveries = [];
  Map<String, List<ApiTrain>> vehiclesMapped = {};
  List<ApiComment> comments = [];
  List<ApiPhoto> photos = [];

  @override
  void initState() {
    super.initState();
    load();
    // loadComments();
  }

  void load() async {
    // final loadedLines = await ApiTxLine.fetchAll(
    //   operatorNationalCode: widget.operator.nationalCode,
    //   pageLength: 1000,
    // );

    final loadedVehicles = await ApiTrain.search(
      operatorId: widget.operator.id,
      pageLength: 1000,
    );

    final photos = await ApiTrainPhotoDetails.fetchAll(
      false,
      tdOperatorId: widget.operator.id,
    );

    Map<String, List<ApiTrain>> mapped = {};
    List<int> liveryIds = [];
    List<ApiTrainLivery> liveries = [];

    for (var v in loadedVehicles.items) {
      final t = v.classObj?.name ?? "Unknown Type";
      if (mapped[t] == null) mapped[t] = [];
      mapped[t]!.add(v);

      if (v.livery != null && !liveryIds.contains(v.livery!.id)) {
        liveryIds.add(v.livery!.id);
        liveries.add(v.livery!);
      }
    }

    setState(() {
      // lines = loadedLines;
      vehicles = loadedVehicles.items;
      vehiclesMapped = mapped;
      this.liveries = liveries;
      this.photos = photos.items;
    });
  }

  // void loadComments() async {
  //   final comments = widget.operator.commentThread == null
  //       ? null
  //       : await ApiComment.fetchByThread(widget.operator.commentThread!);

  //   setState(() {
  //     if (comments != null) this.comments = comments;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          widget.operator.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        Expanded(
          child: AppTabController(
            tabs: [
              // AppTab(
              //   id: "routes",
              //   name: "Routes (${lines.length})",
              //   icon: Icons.route,
              //   child: ListView(
              //     children: [
              //       ...lines.map((x) {
              //         return Card(
              //           child: Row(
              //             children: [
              //               ServiceNumber(
              //                 lineName: x.name,
              //                 operator: x.operatorNationalCode,
              //               ),
              //               const SizedBox(width: 8),
              //               Expanded(
              //                 child: Text(
              //                   x.inboundDescription ??
              //                       x.outboundDescription ??
              //                       "",
              //                 ),
              //               ),
              //             ],
              //           ),
              //         );
              //       }),
              //     ],
              //   ),
              // ),
              AppTab(
                id: "vehicles",
                name: "Vehicles (${vehicles.length})",
                icon: Icons.directions_bus,
                child: ListView(
                  children: [
                    ...vehiclesMapped.entries.map((entry) {
                      return ExpansionTile(
                        title: Text("${entry.key} (${entry.value.length})"),
                        children: [
                          ...entry.value.map(
                            (vehicle) => ListTile(
                              onTap: () {
                                context.go("/tram/${vehicle.id}");
                                // setAppPage(VehiclePage(vehicle: vehicle));
                              },
                              trailing: const Icon(Icons.chevron_right),
                              title: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (vehicle.withdrawn) ...[
                                        Text(
                                          "Withdrawn",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Text(vehicle.displayName),
                                    ],
                                  ),
                                  if (vehicle.livery != null)
                                    SubText(vehicle.livery!.name),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              AppTab(
                id: "photos",
                name: "Vehicle Photos (${photos.length})",
                icon: Icons.camera,
                child: SingleChildScrollView(child: PhotoList(photos: photos)),
              ),
              // AppTab(
              //   id: "liveries",
              //   name: "Liveries (${liveries.length})",
              //   icon: Icons.palette,
              //   child: ListView(
              //     children: [
              //       ...liveries.map(
              //         (x) => Card(
              //           margin: const EdgeInsets.symmetric(
              //             horizontal: 4,
              //             vertical: 3,
              //           ),
              //           child: ListTile(
              //             title: Text(x.name),
              //             trailing: const Icon(Icons.chevron_right),
              //             // leading: LiveryView(
              //             //   livery: x,
              //             //   key: Key(x.id.toString()),
              //             // ),
              //             onTap: () {
              //               context.go("/vehicles?livery=${x.id}");
              //               // setAppPage(VehicleSearchPage(livery: x));
              //             },
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // if (widget.operator.commentThread != null)
              //   AppTab(
              //     id: "comments",
              //     name: "Comments (${comments.length})",
              //     icon: Icons.comment,
              //     child: Padding(
              //       padding: EdgeInsetsGeometry.all(8),
              //       child: CommentThread(
              //         threadId: widget.operator.commentThread!,
              //         comments: comments,
              //         onChange: () {
              //           loadComments();
              //         },
              //       ),
              //     ),
              //   ),
            ],
          ),
        ),
      ],
    );
  }
}
