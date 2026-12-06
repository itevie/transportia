import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:transportia/constants.dart';

class OffsetBar extends StatelessWidget {
  final int currentOffset;
  final int? maxItems;
  final void Function(int offset) offsetCallback;

  const OffsetBar({
    super.key,
    required this.currentOffset,
    required this.offsetCallback,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0');

    final currentPage = (currentOffset ~/ pageSize) + 1;
    final totalPages = maxItems == null ? null : (maxItems! / pageSize).ceil();
    final lastOffset = totalPages == null ? null : (totalPages - 1) * pageSize;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: "First page",
          onPressed: currentOffset == 0 ? null : () => offsetCallback(0),
          icon: const Icon(Icons.first_page),
        ),
        IconButton(
          tooltip: "Previous page",
          onPressed: currentOffset < pageSize
              ? null
              : () => offsetCallback(currentOffset - pageSize),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          totalPages == null
              ? numberFormat.format(currentPage)
              : '${numberFormat.format(currentPage)} / ${numberFormat.format(totalPages)}',
        ),
        IconButton(
          tooltip: "Next page",
          onPressed: lastOffset != null && currentOffset >= lastOffset
              ? null
              : () => offsetCallback(currentOffset + pageSize),
          icon: const Icon(Icons.chevron_right),
        ),
        if (lastOffset != null)
          IconButton(
            tooltip: "Last page",
            onPressed: currentOffset >= lastOffset
                ? null
                : () => offsetCallback(lastOffset),
            icon: const Icon(Icons.last_page),
          ),
      ],
    );
  }
}
