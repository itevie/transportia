import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:transportia/api/model_bus.dart';
import 'package:transportia/api/model_bus_ownership.dart';
import 'package:transportia/theme.dart';
import 'package:transportia/widgets/util/cm_base.dart';
import 'package:transportia/util/text.dart';
import 'package:transportia/util/util.dart';
import 'package:transportia/widgets/livery/livery.dart';
import 'package:transportia/widgets/util/no_photo.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class ModelBusCard extends StatefulWidget {
  // final ApiModelBus model;
  // final ApiModelBusOwnership? ownership;
  final ModelBusWithOwnership model;
  final bool dummy;

  const ModelBusCard({super.key, required this.model, this.dummy = false});

  @override
  State<ModelBusCard> createState() => _ModelBusCardState();
}

class _ModelBusCardState extends State<ModelBusCard> {
  bool detailsExpanded = true;

  @override
  void initState() {
    super.initState();

    detailsExpanded = widget.model.ownership != null ? false : true;
  }

  Widget _linkedText({
    required String text,
    String? id,
    required String route,
  }) {
    bool clickable =
        !(widget.dummy || id == null || id.isEmpty || id == "null");
    return InkWell(
      onTap: !clickable
          ? null
          : () {
              context.push(route.replaceAll(':id', id.toString()));
            },
      child: Text(
        text,
        style: TextStyle(
          color: clickable ? Theme.of(context).colorScheme.primary : null,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }

  Widget _detail(IconData label, Widget value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(label, color: Colors.grey, size: 16),
          const SizedBox(width: 4),
          Expanded(child: value),
        ],
      ),
    );
  }

  Widget _detail2(Widget label, Widget value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label,
          const SizedBox(width: 4),
          Expanded(child: value),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children, {bool? expanded}) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: widget.model.ownership != null
                ? () {
                    setState(() {
                      detailsExpanded = !detailsExpanded;
                    });
                  }
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (widget.model.ownership != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    detailsExpanded ? Icons.expand_more : Icons.chevron_right,
                  ),
                ],
              ],
            ),
          ),
          if (detailsExpanded) ...[const SizedBox(height: 6), ...children],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0');

    final model = widget.model;

    final vehicleDetails = <Widget>[];

    var operator = oneOf([
      model.model.operatorObj?.displayName,
      model.model.operator,
    ]);
    if (operator != null) {
      vehicleDetails.add(
        _detail(
          Icons.business,
          _linkedText(
            text: operator,
            id: model.model.operatorLink,
            route: '/operator/:id',
          ),
        ),
      );
    }

    var livery = oneOf([model.model.liveryObj?.name, model.model.livery]);
    if (livery != null) {
      vehicleDetails.add(
        _detail2(
          isLinux() || model.model.liveryObj == null
              ? Icon(Icons.palette, color: Colors.grey, size: 16)
              : LiveryView(livery: model.model.liveryObj!, size: 16),
          _linkedText(
            text: livery,
            id: model.model.liveryLink.toString(),
            route: '/livery/:id',
          ),
        ),
      );
    }

    var fleet = oneOf([model.model.vehicleObj?.fleet, model.model.fleetNumber]);
    var reg = oneOf([model.model.vehicleObj?.reg, model.model.registration]);
    if (reg != null || fleet != null) {
      vehicleDetails.add(
        _detail(
          Icons.numbers,
          _linkedText(
            text: [?reg, ?fleet].join(' - '),
            id: model.model.vehicleLink.toString(),
            route: '/vehicle/:id',
          ),
        ),
      );
    }

    var vehicleType = oneOf([
      model.model.vehicleTypeObj?.name,
      model.model.vehicleType,
    ]);
    if (vehicleType != null) {
      vehicleDetails.add(
        _detail(
          Icons.directions_bus,
          _linkedText(
            text: vehicleType,
            id: model.model.vehicleTypeLink.toString(),
            route: '/vehicle-type/:id',
          ),
        ),
      );
    }

    var routeNumber = oneOf([
      model.model.routeObj?.name,
      model.model.routeNumber,
    ]);
    var destination = oneOf([
      model.model.destination,
      model.model.routeObj?.outboundDescription,
    ]);
    if (routeNumber != null || destination != null) {
      vehicleDetails.add(
        _detail(
          Icons.route,
          _linkedText(
            text: [
              if (model.model.routeNumber != null) model.model.routeNumber!,
              if (model.model.destination != null) model.model.destination!,
            ].join(' - '),
            id: model.model.routeLink,
            route: '/route/:id',
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.dummy
            ? null
            : () {
                context.go('/model-bus/${model.model.id}');
              },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image
            Container(
              color: cardBgColor(context),
              width: double.infinity,
              height: 150,
              child: Stack(
                children: [
                  Positioned.fill(
                    child:
                        widget.model.model.photo == null &&
                            widget.model.ownership?.photo == null
                        ? noPhoto()
                        : Image.network(
                            (widget.model.ownership?.photo ??
                                    widget.model.model.photo)!
                                .withSize(150),
                            fit: BoxFit.cover,
                          ),
                  ),

                  if (!widget.dummy)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: createCm(context, [
                        CmContext.hasPhoto,
                      ], widget.model),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    model.model.manufacturer,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  Text(
                    [
                      model.model.productCode,
                      '1:${model.model.scale}',
                    ].join(' • '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),

                  const SizedBox(height: 4),

                  // Vehicle details
                  _section(
                    'Vehicle',
                    vehicleDetails,
                    expanded: detailsExpanded,
                  ),

                  // Certificate
                  if (model.model.hasCertificate)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          if (model.ownership?.certificateNumber != null)
                            Text(
                              'Cert #${numberFormat.format(model.ownership!.certificateNumber)}/${numberFormat.format(model.model.certificateMax)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          else
                            Text(
                              'Cert (max ${numberFormat.format(model.model.certificateMax)})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),

                  // Release information
                  if (model.model.released != null) ...[
                    const SizedBox(height: 8),
                    SubText('Released: ${model.model.released}'),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
