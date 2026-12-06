import 'package:transportia/api/api.dart';

class ApiTrainOperator {
  final int id;
  final String name;
  final String? location;
  final String? website;

  ApiTrainOperator({
    required this.id,
    required this.name,
    this.location,
    this.website,
  });

  factory ApiTrainOperator.fromJson(Map<String, dynamic> json) {
    return ApiTrainOperator(
      id: json["id"],
      name: json["name"],
      location: json["location"],
      website: json["website"],
    );
  }

  ApiTrainOperator copyWith({
    int? id,
    String? name,
    String? location,
    String? website,
  }) {
    return ApiTrainOperator(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      website: website ?? this.website,
    );
  }

  static Future<List<ApiTrainOperator>> search(String search) async {
    final data = await Api().get(
      "/train-operators?query=${Uri.encodeQueryComponent(search)}",
    );

    return (data as List)
        .map((json) => ApiTrainOperator.fromJson(json))
        .toList();
  }

  static Future<ApiTrainOperator?> get(int id) async {
    final data = await Api().get("/train-operators/$id");

    if (data == null) {
      return null;
    }

    return ApiTrainOperator.fromJson(data);
  }
}
