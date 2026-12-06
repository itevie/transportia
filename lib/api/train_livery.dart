import 'package:transportia/api/api.dart';

class ApiTrainLivery {
  final int id;
  final String name;
  final String? css;
  final String? textColour;

  ApiTrainLivery({
    required this.id,
    required this.name,
    this.css,
    this.textColour,
  });

  factory ApiTrainLivery.fromJson(Map<String, dynamic> json) {
    return ApiTrainLivery(
      id: json["id"],
      name: json["name"],
      css: json["css"],
      textColour: json["text_colour"],
    );
  }

  ApiTrainLivery copyWith({
    int? id,
    String? name,
    String? css,
    String? textColour,
  }) {
    return ApiTrainLivery(
      id: id ?? this.id,
      name: name ?? this.name,
      css: css ?? this.css,
      textColour: textColour ?? this.textColour,
    );
  }

  static Future<List<ApiTrainLivery>> search(String search) async {
    final data = await Api().get(
      "/train-liveries?query=${Uri.encodeQueryComponent(search)}",
    );

    return (data as List).map((json) => ApiTrainLivery.fromJson(json)).toList();
  }

  static Future<ApiTrainLivery?> get(int id) async {
    final data = await Api().get("/train-liveries/$id");

    if (data == null) {
      return null;
    }

    return ApiTrainLivery.fromJson(data);
  }
}
