import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/theme.dart';
import 'package:transportia/widgets/util/cm_base.dart';
import 'package:transportia/widgets/util/sub_text.dart';
import 'package:transportia/widgets/util/withdrawn.dart';

class TramCard extends StatefulWidget {
  final ApiTrain vehicle;
  final bool dummy;
  final VoidCallback? reload;

  const TramCard({
    super.key,
    required this.vehicle,
    this.dummy = false,
    this.reload,
  });

  @override
  State<TramCard> createState() => _TramCardState();
}

class _TramCardState extends State<TramCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.dummy
            ? null
            : () {
                context.go("/tram/${widget.vehicle.id}");
              },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: cardBgColor(context),
              width: double.infinity,
              height: 150,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: widget.vehicle.photo == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.broken_image),
                              Text("No Photo"),
                            ],
                          )
                        : Image.network(
                            widget.vehicle.photo!.withSize(150),
                            fit: BoxFit.cover,
                          ),
                  ),
                  if (!widget.dummy)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: createCm(
                        context,
                        [CmContext.hasPhoto],
                        widget.vehicle,
                        reload: widget.reload,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${widget.vehicle.fleet}",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.vehicle.withdrawn) ...[
                        const SizedBox(width: 8),
                        const Withdrawn(),
                      ],
                    ],
                  ),
                  if (widget.vehicle.classObj != null)
                    Text(
                      widget.vehicle.classObj!.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  Row(
                    children: [
                      if (widget.vehicle.operator != null)
                        Flexible(
                          child: InkWell(
                            onTap: widget.dummy
                                ? null
                                : () {
                                    context.push(
                                      "/tram-operator/${widget.vehicle.operator!.id}",
                                    );
                                  },
                            child: Text(widget.vehicle.operator!.name),
                          ),
                        ),

                      if (widget.vehicle.garage != null) ...[
                        const SizedBox(width: 4),
                        SubText("- ${widget.vehicle.garage!}"),
                      ],
                    ],
                  ),

                  if (widget.vehicle.livery != null)
                    SubText(widget.vehicle.livery!.name),
                  SubText("${widget.vehicle.trainType.displayName}"),
                  SubText(widget.vehicle.status.displayName),
                  // if (widget.vehicle.vehicleType != null)
                  //   Align(
                  //     alignment: Alignment.center,
                  //     child: Row(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         if (widget.vehicle.livery != null) ...[
                  //           Tooltip(
                  //             message: widget.vehicle.livery!.name,
                  //             child: LiveryView(
                  //               livery: widget.vehicle.livery!,
                  //               size: 32,
                  //               key: Key(widget.vehicle.id.toString()),
                  //             ),
                  //           ),
                  //           Spacer(),
                  //         ],
                  //         ...vehicleIcons(widget.vehicle),
                  //       ],
                  //     ),
                  //   ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
