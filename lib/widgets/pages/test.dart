import 'package:flutter/material.dart';
import 'package:transportia/widgets/pages/search/vehicle_search.dart';

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [SizedBox(height: 300, child: Card(child: Text("Hello2")))],
      ),
    );
  }
}
