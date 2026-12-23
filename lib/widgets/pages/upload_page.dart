import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/util/mobile.dart';
import 'package:transportia/widgets/inputs/search_filtering/main_obj.dart';
import 'package:transportia/widgets/object/image_card.dart';
import 'package:transportia/widgets/pages/search/photo_search_page.dart';
import 'package:transportia/widgets/prompts/error.dart';
import 'package:transportia/widgets/prompts/general_confirm.dart';
import 'package:transportia/widgets/prompts/photo_type.dart';
import 'package:transportia/widgets/prompts/progress.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/util/date.dart';
import 'package:transportia/util/images.dart';
import 'package:transportia/widgets/lists/photo_list.dart';

class UploadPage extends StatefulWidget {
  final SearchFilters? filters;
  const UploadPage({super.key, this.filters});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  int refreshKey = 0;
  @override
  void initState() {
    super.initState();
  }

  void upload({List<XFile>? prefilImages, PhotoType? prefillPhotoType}) async {
    final photoType =
        prefillPhotoType ?? await showPhotoTypePrompt(context: context);

    if (photoType == null) return;

    var images = prefilImages ?? await pickImages();

    final duplicates = await ApiPhoto.checkFilenames(images);

    if (duplicates.isNotEmpty) {
      final remove = await showDuplicatesPrompt(context, duplicates);
      images.removeWhere((x) => remove.contains(x));
    }

    if (images.isEmpty) return;

    List<XFile> conflicts = [];

    try {
      await showLoadingPrompt(
        // ignore: use_build_context_synchronously
        context,
        (onProgress) => ApiPhoto.upload(
          images,
          photoType,
          onProgress: onProgress,
          onConflict: (conflict) => conflicts.add(conflict),
        ),
        title: const Text("Uploading photos"),
        message: const Text("Please wait while your photos upload…"),
      );
    } catch (e) {
      final confirm = await showConfirmModal(
        // ignore: use_build_context_synchronously
        context,
        title: "An error occurred",
        child: Text(
          "An error occurred while uploading your photos. If you choose to retry you may be asked to fix duplicates as some may have been uploaded.\n\nError: ${e.toString()}",
        ),
      );

      if (confirm == true) {
        upload(prefilImages: images, prefillPhotoType: photoType);
      }
    } finally {
      if (conflicts.isNotEmpty) {
        showErrorPrompt(
          // ignore: use_build_context_synchronously
          context,
          "Some of the photos you uploaded are identical to previous ones (${conflicts.length}), so they were not uploaded",
        );
      }

      setState(() {
        refreshKey++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<CurrentUserStore>();

    final filters = widget.filters ?? SearchFilters();
    filters.author = user.user;

    return Column(
      children: [
        Row(
          children: [
            Text(
              "Your Uploads",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            Spacer(),
            FilledButton.icon(
              onPressed: upload,
              label: const Text("Upload"),
              icon: const Icon(Icons.upload),
            ),
          ],
        ),
        Expanded(
          child: PhotoSearchPage(
            key: ValueKey(refreshKey),
            filters: filters,
            isNested: true,
          ),
        ),
      ],
    );
  }
}

Future<List<XFile>> showDuplicatesPrompt(
  BuildContext context,
  Map<String, (XFile, ApiPhoto)> duplicates,
) async {
  final uploadAnyway = <String, bool>{
    for (final name in duplicates.keys) name: false,
  };

  final result = await showDialog<List<XFile>>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Duplicate Photos Found"),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final imageWidth = isMobile(context)
                        ? constraints.maxWidth
                        : ((constraints.maxWidth - 48) / 2).clamp(0.0, 400.0);

                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: duplicates.entries.map((duplicate) {
                          final file = duplicate.value.$1;
                          final photo = duplicate.value.$2;

                          final uploadedImage = SizedBox(
                            width: imageWidth,
                            child: AspectRatio(
                              aspectRatio: 4 / 3,
                              child: ImageCardPath(
                                title: file.name,
                                file: File(file.path),
                              ),
                            ),
                          );

                          final existingImage = SizedBox(
                            width: imageWidth,
                            child: AspectRatio(
                              aspectRatio: 4 / 3,
                              child: ImageCard(
                                title: photo.fileName,
                                url: photo.withSize(200),
                              ),
                            ),
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Column(
                              children: [
                                if (isMobile(context)) ...[
                                  const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text("New upload"),
                                  ),
                                  const SizedBox(height: 8),
                                  uploadedImage,
                                  const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Icon(Icons.arrow_downward),
                                  ),
                                  const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text("Existing photo"),
                                  ),
                                  const SizedBox(height: 8),
                                  existingImage,
                                ] else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      uploadedImage,
                                      const Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Icon(Icons.chevron_right),
                                      ),
                                      existingImage,
                                    ],
                                  ),

                                Center(
                                  child: SizedBox(
                                    width: isMobile(context)
                                        ? imageWidth
                                        : (imageWidth * 2) + 48,
                                    child: CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text("Upload Anyway"),
                                      value: uploadAnyway[duplicate.key],
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      onChanged: (value) {
                                        setState(() {
                                          uploadAnyway[duplicate.key] =
                                              value ?? false;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  final skipped = duplicates.entries
                      .where((entry) => uploadAnyway[entry.key] != true)
                      .map((entry) => entry.value.$1)
                      .toList();

                  Navigator.pop(context, skipped);
                },
                child: const Text("Continue"),
              ),
            ],
          );
        },
      );
    },
  );

  return result ?? [];
}
