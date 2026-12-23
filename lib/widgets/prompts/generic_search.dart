import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:transportia/util/mobile.dart';
import 'package:transportia/widgets/util/shortcut_tooltip.dart';
import 'package:transportia/widgets/util/sub_text.dart';

Future<T?> showSearchPrompt<T>({
  required BuildContext context,
  required Future<List<T>> Function(String query) search,
  required Widget Function(T item) widgetBuilder,
  String title = "Search",
  String hintText = "Search...",
  bool showSearch = true,
  bool preSearch = false,
  VoidCallback? addNew,
}) async {
  return showDialog<T>(
    context: context,
    builder: (context) {
      return _SearchPrompt<T>(
        search: search,
        widget: widgetBuilder,
        title: title,
        hintText: hintText,
        showSearch: showSearch,
        preSearch: preSearch,
        addNew: addNew,
      );
    },
  );
}

class _SearchPrompt<T> extends StatefulWidget {
  final Future<List<T>> Function(String query) search;
  final Widget Function(T item) widget;
  final String title;
  final String hintText;
  final bool showSearch;
  final bool preSearch;
  final VoidCallback? addNew;

  const _SearchPrompt({
    required this.search,
    required this.widget,
    required this.title,
    required this.hintText,
    required this.showSearch,
    required this.preSearch,
    this.addNew,
  });

  @override
  State<_SearchPrompt<T>> createState() => _SearchPromptState<T>();
}

class _SearchPromptState<T> extends State<_SearchPrompt<T>> {
  final controller = TextEditingController();

  int _searchId = 0;

  List<T> results = [];
  bool loading = false;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    if (widget.showSearch == false || widget.preSearch) load();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();

    final searchId = ++_searchId;

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.isEmpty) {
        setState(() {
          results = [];
          loading = false;
        });
        return;
      }

      setState(() {
        loading = true;
      });

      try {
        final newResults = await widget.search(query);

        if (!mounted || searchId != _searchId) return;

        setState(() {
          results = newResults;
          loading = false;
        });
      } catch (_) {
        if (!mounted || searchId != _searchId) return;

        setState(() {
          results = [];
          loading = false;
        });
      }
    });
  }

  void load() async {
    try {
      final newResults = await widget.search("");

      if (!mounted) return;

      setState(() {
        results = newResults;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        results = [];
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.title),
          if (widget.addNew != null)
            IconButton(
              onPressed: () {
                widget.addNew!();
              },
              icon: const Icon(Icons.add),
              tooltip: 'Create New',
            ),
        ],
      ),
      content: SizedBox(
        width: 500,
        height: 400,
        child: Column(
          children: [
            if (widget.showSearch) ...[
              TextField(
                controller: controller,
                autofocus: true,
                onChanged: _onSearchChanged,
                onSubmitted: (_) {
                  if (HardwareKeyboard.instance.isShiftPressed &&
                      results.length == 1 &&
                      !loading) {
                    Navigator.pop(context, results.first);
                  }
                },
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),
            ],

            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final item = results[index];

                        return ListTile(
                          title: widget.widget(item),
                          onTap: () {
                            Navigator.pop(context, item);
                          },
                        );
                      },
                    ),
            ),
            if (!isMobile(context) && results.length == 1)
              Row(
                children: [
                  shortcutText(context, shortcut: "shift + enter"),
                  const SizedBox(width: 4),
                  SubText("to select only result"),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
