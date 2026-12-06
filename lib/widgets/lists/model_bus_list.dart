import 'package:flutter/material.dart';
import 'package:transportia/api/model_bus.dart';
import 'package:transportia/theme.dart';
import 'package:transportia/widgets/object/model_bus.dart';

class ModelBusList extends StatelessWidget {
  final List<ModelBusWithOwnership> modelBuses;
  final VoidCallback? reload;

  const ModelBusList({super.key, required this.modelBuses, this.reload});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.all(8),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: responsiveGridDelegate(
        context,
        minCardHeight: 500,
        minCardWidth: 300,
      ),
      itemCount: modelBuses.length,
      itemBuilder: (context, index) {
        final model = modelBuses[index];

        return ModelBusCard(model: model);
      },
    );
  }
}
