import 'package:flutter/material.dart';
import 'package:transportia/api/photo.dart';

void showExifDialoig(BuildContext context, ApiPhoto photo) {
  showDialog(
    context: context,
    builder: (context) {
      return _ExifDialog(photo: photo);
    },
  );
}

class _ExifDialog extends StatefulWidget {
  final ApiPhoto photo;

  const _ExifDialog({required this.photo});

  @override
  State<_ExifDialog> createState() => _ExifDialogState();
}

class _ExifDialogState extends State<_ExifDialog> {
  bool showMore = false;

  Map<String, dynamic> get exif => widget.photo.exif ?? {};

  dynamic getExif(String section, String key) {
    final data = exif[section];
    if (data is! Map) return null;
    return data[key];
  }

  String? get cameraModel {
    final value = exif['tiff'] is Map ? exif['tiff']['Model'] : null;

    return value?.toString().replaceAll('"', '');
  }

  String formatValue(dynamic value) {
    if (value == null) return 'Unknown';

    if (value is Map) {
      return value.entries
          .map((e) => '${e.key}: ${formatValue(e.value)}')
          .join(', ');
    }

    if (value is List) {
      return value.map(formatValue).join(', ');
    }

    return value.toString();
  }

  String formatLabel(String key) {
    return key
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match[1]} ${match[2]}',
        )
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  Widget settingCard({
    required IconData icon,
    required String label,
    required dynamic value,
  }) {
    if (value == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  formatValue(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 18),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget exifSection(String title, dynamic data) {
    if (data is! Map || data.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeader(title),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: data.entries.map<Widget>((entry) {
              final isLast = entry.key == data.keys.last;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            formatLabel(entry.key.toString()),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: Text(
                            formatValue(entry.value),
                            textAlign: TextAlign.end,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final aperture = getExif('exif', 'FNumber');
    final iso = getExif('exif', 'PhotographicSensitivity');
    final focalLength = getExif('exif', 'FocalLength');
    final flash = getExif('exif', 'Flash');
    final exposureTime = getExif('exif', 'ExposureTime');

    final hasSettings = [
      aperture,
      focalLength,
      exposureTime,
      iso,
      flash,
    ].any((value) => value != null);

    final isPhone = isPhoneCamera(cameraModel);

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 16, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      title: Row(children: [const Expanded(child: Text('Photo details'))]),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cameraModel != null && cameraModel!.isNotEmpty) ...[
                Center(
                  child: Column(
                    children: [
                      Icon(
                        isPhone
                            ? Icons.smartphone
                            : Icons.photo_camera_outlined,
                        size: 38,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cameraModel!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isPhone ? "Phone" : 'Camera',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (hasSettings) ...[
                sectionHeader('Camera Settings'),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 360 ? 2 : 1;

                    return GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 75, // Fixed height
                      ),
                      children: [
                        settingCard(
                          icon: Icons.camera_outlined,
                          label: 'Aperture',
                          value: aperture == null
                              ? null
                              : 'f/${formatValue(aperture)}',
                        ),
                        settingCard(
                          icon: Icons.zoom_in,
                          label: 'Focal length',
                          value: focalLength == null
                              ? null
                              : '${formatValue(focalLength)} mm',
                        ),
                        settingCard(
                          icon: Icons.shutter_speed,
                          label: 'Exposure time',
                          value: exposureTime,
                        ),
                        settingCard(icon: Icons.iso, label: 'ISO', value: iso),
                        settingCard(
                          icon: Icons.flash_on_outlined,
                          label: 'Flash',
                          value: flash,
                        ),
                      ].where((widget) => widget is! SizedBox).toList(),
                    );
                  },
                ),
              ],

              const SizedBox(height: 12),

              Divider(color: colorScheme.outlineVariant),

              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  setState(() => showMore = !showMore);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.data_object, color: colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              showMore ? 'View less' : 'View more',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'All available EXIF metadata',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        showMore
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                      ),
                    ],
                  ),
                ),
              ),

              if (showMore) ...[
                exifSection('EXIF', exif['exif']),
                exifSection('TIFF', exif['tiff']),
                ...exif.entries
                    .where(
                      (entry) => entry.key != 'exif' && entry.key != 'tiff',
                    )
                    .map(
                      (entry) => exifSection(
                        formatLabel(entry.key.toString()),
                        entry.value,
                      ),
                    ),
              ],

              if (exif.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'No EXIF data available for this photo.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

bool isPhoneCamera(String? model) {
  if (model == null || model.isEmpty) return false;

  final value = model.toLowerCase();

  const phonePatterns = [
    'iphone',
    'samsung',
    "galaxy",
    'sm-',
    'pixel',
    'huawei',
    'honor',
    'xiaomi',
    'redmi',
    'poco',
    'oneplus',
    'oppo',
    'vivo',
    'realme',
    'motorola',
    'moto ',
    'nothing phone',
    'sony xperia',
    'nokia',
    'lg-',
  ];

  return phonePatterns.any(value.contains);
}
