import 'package:transportia/api/api.dart';

class ApiTrainClass {
  final int id;
  final String name;

  ApiTrainClass({required this.id, required this.name});

  factory ApiTrainClass.fromJson(Map<String, dynamic> json) {
    return ApiTrainClass(id: json["id"], name: json["name"]);
  }

  ApiTrainClass copyWith({int? id, String? name}) {
    return ApiTrainClass(id: id ?? this.id, name: name ?? this.name);
  }

  static Future<List<ApiTrainClass>> search(String search) async {
    final data = await Api().get(
      "/train-types?query=${Uri.encodeQueryComponent(search)}",
    );

    return (data as List).map((json) => ApiTrainClass.fromJson(json)).toList();
  }

  static Future<ApiTrainClass?> get(int id) async {
    final data = await Api().get("/train-types/$id");

    if (data == null) {
      return null;
    }

    return ApiTrainClass.fromJson(data);
  }
}
