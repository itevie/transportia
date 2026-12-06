import 'package:dawn_ui_flutter/util.dart';
import 'package:flutter/material.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/theme.dart';

import 'package:transportia/widgets/object/train_card.dart';

class TrainList extends StatelessWidget {
  final List<ApiTrain> vehicles;
  final VoidCallback? reload;

  const TrainList({super.key, required this.vehicles, this.reload});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.all(8),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: responsiveGridDelegate(
            context,
            minCardWidth: 250,
            minCardHeight: 300,
          ),
          itemCount: vehicles.length,
          itemBuilder: (context, index) {
            final vehicle = vehicles[index];

            return TramCard(vehicle: vehicle, reload: reload);
          },
        ),
        InkWell(
          onTap: () {
            openUrl(
              "https://docs.google.com/spreadsheets/d/14nT4XBiztzcyNSRklmhxGC5BW2i8Ll4inXG-3ZSnUKI/pub",
            );
          },
          child: Text(
            "Train data from this spreadsheet",
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
