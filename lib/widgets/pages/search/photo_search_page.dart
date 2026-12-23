import 'package:flutter/material.dart';

import 'package:transportia/api/photo.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/util/mobile.dart';

import 'package:transportia/widgets/inputs/search_filtering/filter_type.dart';
import 'package:transportia/widgets/inputs/search_filtering/main_obj.dart';

import 'package:transportia/widgets/lists/photo_list.dart';
import 'package:transportia/widgets/util/fully_search_page.dart';

class PhotoSearchPage extends StatefulWidget {
  final SearchFilters? filters;
  final bool dontManageUrl;

  final bool isNested;

  const PhotoSearchPage({
    super.key,
    this.isNested = false,
    this.filters,
    this.dontManageUrl = false,
  });

  @override
  State<PhotoSearchPage> createState() => _PhotoSearchPageState();
}

class _PhotoSearchPageState extends State<PhotoSearchPage> {
  bool photoTypeSelectorShown = false;

  @override
  Widget build(BuildContext context) {
    return FullySearchPage<ApiPhoto>(
      searchHint: "Search",
      filters: [SearchFilter.author, SearchFilter.photoUnique],
      prefilFilters: widget.filters,
      orderByType: OrderByType.photo,
      queryPaginated: (filters) async {
        return await ApiPhoto.fetchAll(
          search: filters.query == null || filters.query!.isEmpty
              ? null
              : filters.query,
          authorId: filters.author?.id,
          offset: filters.offset,
          unique: filters.unique,
          photoType: filters.photoType,
        );
      },
      isNested: widget.isNested,
      nestedExternalLink: (query) => "/photos?$query",
      rightWidget: (filters, reload) {
        if (isMobile(context) && !photoTypeSelectorShown) {
          return IconButton(
            tooltip: "Select photo type to show",
            onPressed: () {
              setState(() {
                photoTypeSelectorShown = true;
              });
            },
            icon: const Icon(Icons.chevron_left),
          );
        }

        return SegmentedButton<PhotoType?>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              tooltip: "Show all photos",
              value: null,
              icon: Icon(Icons.photo_library),
            ),
            ButtonSegment(
              tooltip: "Show bus photos",
              value: PhotoType.bus,
              icon: Icon(Icons.directions_bus),
            ),
            ButtonSegment(
              tooltip: "Show tram photos",
              value: PhotoType.tram,
              icon: Icon(Icons.tram),
            ),
            ButtonSegment(
              tooltip: "Show train photos",
              value: PhotoType.train,
              icon: Icon(Icons.train),
            ),
            ButtonSegment(
              tooltip: "Show model bus photos",
              value: PhotoType.modelBus,
              icon: Icon(Icons.directions_bus_filled),
            ),
          ],
          selected: {filters.photoType},
          onSelectionChanged: (selection) {
            filters.photoType = selection.first;
            reload();

            setState(() {
              photoTypeSelectorShown = false;
            });
          },
        );
      },
      dontManageUrl: widget.dontManageUrl,
      results: (results) => Expanded(
        child: SingleChildScrollView(child: PhotoList(photos: results)),
      ),
    );
  }
}
