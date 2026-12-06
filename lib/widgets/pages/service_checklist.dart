import 'package:dawn_ui_flutter/prompts/prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

import 'package:transportia/api/checklist.dart';
import 'package:transportia/api/checklist_item.dart';
import 'package:transportia/api/tx_line.dart';
import 'package:transportia/widgets/object/small/tram.dart';
import 'package:transportia/widgets/object/small/vehicle.dart';
import 'package:transportia/widgets/prompts/big_button_selector.dart';
import 'package:transportia/widgets/prompts/operator_search.dart';
import 'package:transportia/widgets/prompts/route_checklist_prompt.dart';
import 'package:transportia/widgets/prompts/service_presets.dart';
import 'package:transportia/util/checklist_manager.dart';
import 'package:transportia/widgets/service_number.dart';
import 'package:transportia/widgets/util/offset.dart';
import 'package:transportia/widgets/util/sub_text.dart';
import 'package:transportia/widgets/util/t_search_bar.dart';
import 'package:transportia/widgets/util/toasts.dart';

class ServiceChecklist extends StatefulWidget {
  final ApiChecklist checklist;

  const ServiceChecklist({super.key, required this.checklist});

  @override
  State<ServiceChecklist> createState() => _ServiceChecklistState();
}

class _ServiceChecklistState extends State<ServiceChecklist> {
  late ApiChecklist checklist;
  // late TextEditingController searchController;
  String query = "";
  late List<ApiChecklistItem> allItems;

  bool loading = false;

  List<ApiChecklistItem> items = [];
  List<int> ignoredChecks = [];

  bool completedOnly = false;
  int currentOffset = 0;

  @override
  void initState() {
    super.initState();

    // searchController = TextEditingController();

    checklist = widget.checklist;

    reload();
  }

  void reload() async {
    setState(() {
      loading = true;
    });
    final items = await widget.checklist.getItems(
      offset: currentOffset,
      search: query.isEmpty ? null : query,
      completed: completedOnly == false ? null : true,
    );

    final newChecklist = await ApiChecklist.fetch(checklist.id);

    setState(() {
      allItems = items;
      this.items = items;
      checklist = newChecklist;
      loading = false;
    });
  }

  void search() async {
    final items = await widget.checklist.getItems(
      offset: currentOffset,
      search: query.isEmpty ? null : query,
      completed: completedOnly == false ? null : true,
    );

    setState(() {
      allItems = items;
      this.items = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sortedItems = [...items]
      ..sort((a, b) {
        final aName = ({
          ChecklistType.service: () => a.txLine.name,
          ChecklistType.vehicle: () => a.vehicle.name,
          ChecklistType.tram: () => a.tram.fleet,
        })[checklist.checklistType]!().trim().toLowerCase();

        final bName = ({
          ChecklistType.service: () => b.txLine.name,
          ChecklistType.vehicle: () => b.vehicle.name,
          ChecklistType.tram: () => b.tram.fleet,
        })[checklist.checklistType]!().trim().toLowerCase();

        final aNumber = int.tryParse(aName);
        final bNumber = int.tryParse(bName);

        if (aNumber != null && bNumber != null) {
          return aNumber.compareTo(bNumber);
        }

        if (aNumber != null) return -1;
        if (bNumber != null) return 1;

        return aName.compareTo(bName);
      });

    // .where((x) => completedOnly ? x.completedAt != null : true).toList()

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TSearchBar(
              hintText: "Search in this checklist...",
              // controller: searchController,
              onChanged: (v) {
                setState(() {
                  query = v;
                });
                search();
              },
            ),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                InkWell(
                  onTap: () {
                    context.go("/checklist/${checklist.id}/edit");
                  },
                  child: Text(
                    "Edit Checklist",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),

                Text(
                  "${checklist.completedItemCount}/${checklist.itemCount} completed",
                ),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: completedOnly,
                      onChanged: (v) {
                        setState(() {
                          currentOffset = 0;
                          completedOnly = v ?? false;
                        });

                        search();
                      },
                    ),
                    const Text("Completed?"),
                  ],
                ),
              ],
            ),

            sortedItems.isEmpty
                ? Expanded(
                    child: Center(
                      child: loading
                          ? CircularProgressIndicator()
                          : Text(
                              completedOnly
                                  ? "Nothing completed yet!"
                                  : "No services yet, click the + to add some!",
                            ),
                    ),
                  )
                : Expanded(
                    child: ListView.builder(
                      itemCount: sortedItems.length,
                      itemBuilder: (context, index) {
                        final item = sortedItems[index];
                        return Card(
                          child: Row(
                            children: [
                              if (checklist.checklistType ==
                                  ChecklistType.service) ...[
                                ServiceNumber(
                                  lineName: item.txLine.name,
                                  operator: item.txLine.operatorNationalCode,
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(
                                    item.txLine.inboundDescription ??
                                        item.txLine.outboundDescription ??
                                        "",
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ] else if (checklist.checklistType ==
                                  ChecklistType.vehicle) ...[
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsetsGeometry.all(8),
                                    child: VehicleSmall(vehicle: item.vehicle),
                                  ),
                                ),
                              ] else if (checklist.checklistType ==
                                  ChecklistType.tram) ...[
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsetsGeometry.all(8),
                                    child: TramSmall(vehicle: item.tram),
                                  ),
                                ),
                              ],

                              Checkbox(
                                key: Key("${item.id}:${item.objId}"),
                                value: item.completedAt != null,
                                onChanged: (_) async {
                                  if (ignoredChecks.contains(item.id)) return;
                                  ignoredChecks.add(item.id);

                                  try {
                                    await item.toggleCompleted();
                                    reload();
                                  } finally {
                                    ignoredChecks.remove(item.id);
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
            Center(
              child: OffsetBar(
                maxItems: completedOnly
                    ? checklist.completedItemCount
                    : checklist.itemCount,
                currentOffset: currentOffset,
                offsetCallback: (newOffset) {
                  setState(() {
                    currentOffset = newOffset;
                  });
                  search();
                },
              ),
            ),
          ],
        ),

        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () async {
              await checklistAddFully(context, checklist, reload: reload);
            },
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
