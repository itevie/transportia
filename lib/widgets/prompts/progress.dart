import 'package:flutter/material.dart';

Future<T> showLoadingPrompt<T>(
  BuildContext context,
  Future<T> Function(
    void Function(String fileName, double progress, int current, int max)
    onProgress,
  )
  future, {
  Widget? title,
  Widget? message,
}) async {
  var progress = 0.0;
  String? fileName;
  StateSetter? updateDialog;
  int current = 0;
  int max = 0;

  final dialogFuture = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: StatefulBuilder(
        builder: (context, setState) {
          updateDialog = setState;

          return AlertDialog(
            title: title,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Uploading $fileName [$current/$max]"),
                const SizedBox(height: 16),
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Text("${(progress).toStringAsFixed(0)}%"),
              ],
            ),
          );
        },
      ),
    ),
  );

  final navigator = Navigator.of(context, rootNavigator: true);

  try {
    final result = await future((name, value, c, m) {
      progress = value;
      fileName = name;
      current = c;
      max = m;
      updateDialog?.call(() {});
    });

    navigator.pop();
    await dialogFuture;
    return result;
  } catch (_) {
    navigator.pop();
    await dialogFuture;
    rethrow;
  }
}
