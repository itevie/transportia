import 'package:transportia/api/api.dart';
import 'package:transportia/api/paginated_response.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/train_livery.dart';
import 'package:transportia/api/train_class.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/constants.dart';

class ApiTrain {
  final int id;
  final int? operatorId;
  final ApiTrainOperator? operator;
  final String fleet;
  final int? liveryId;
  final ApiTrainLivery? livery;
  final int? classId;
  final ApiTrainClass? classObj;
  final String? garage;
  final bool withdrawn;
  final String? name;
  final String? branding;
  final ApiPhoto? photo;
  final String? notes;
  final ApiTrainType trainType;
  final ApiTrainStatusType status;
  final bool? isFavourited;

  String get displayName => "$fleet - ${classObj?.name}";

  ApiTrain({
    required this.id,
    this.operatorId,
    this.operator,
    required this.fleet,
    this.liveryId,
    this.livery,
    this.classId,
    this.classObj,
    this.garage,
    this.withdrawn = false,
    this.name,
    this.branding,
    this.isFavourited,
    this.photo,
    this.notes,
    required this.trainType,
    required this.status,
  });

  factory ApiTrain.fromJson(Map<String, dynamic> json) {
    return ApiTrain(
      id: json["id"],
      operatorId: json["operator_id"],
      operator: json["operator"] == null
          ? null
          : ApiTrainOperator.fromJson(json["operator"]),
      fleet: json["fleet"],
      liveryId: json["livery_id"],
      livery: json["livery"] == null
          ? null
          : ApiTrainLivery.fromJson(json["livery"]),
      classId: json["class_id"],
      classObj: json["class_obj"] == null
          ? null
          : ApiTrainClass.fromJson(json["class_obj"]),
      garage: json["garage"],
      withdrawn: json["withdrawn"] == true || json["withdrawn"] == 1,
      name: json["name"],
      branding: json["branding"],
      photo: json["photo"] == null ? null : ApiPhoto.fromJson(json["photo"]),
      notes: json["notes"],
      status: ApiTrainStatusType.fromJson(json["status"]),
      trainType: ApiTrainType.fromJson(json["train_type"]),
      isFavourited: json["is_favourited"],
    );
  }

  ApiTrain copyWith({
    int? id,
    int? operatorId,
    ApiTrainOperator? operator,
    String? fleet,
    int? liveryId,
    ApiTrainLivery? livery,
    int? classId,
    ApiTrainClass? classObj,
    String? garage,
    bool? withdrawn,
    String? name,
    String? branding,
    bool? isFavourited,
  }) {
    return ApiTrain(
      id: id ?? this.id,
      operatorId: operatorId ?? this.operatorId,
      operator: operator ?? this.operator,
      fleet: fleet ?? this.fleet,
      liveryId: liveryId ?? this.liveryId,
      livery: livery ?? this.livery,
      classId: classId ?? this.classId,
      classObj: classObj ?? this.classObj,
      garage: garage ?? this.garage,
      withdrawn: withdrawn ?? this.withdrawn,
      name: name ?? this.name,
      branding: branding ?? this.branding,
      isFavourited: isFavourited ?? this.isFavourited,
      trainType: trainType,
      status: status,
    );
  }

  static Future<ApiPaginationResponse<ApiTrain>> search({
    String? search,
    int? operatorId,
    String? fleet,
    int? liveryId,
    int? classId,
    String? garage,
    bool? withdrawn,
    String? name,
    String? branding,
    ApiTrainType? trainType,
    ApiTrainStatusType? status,
    int? pageLength = pageSize,
    int? offset,
  }) async {
    String query = "";

    var parts = [
      ("search", search),
      ("operator", operatorId),
      ("fleet", fleet),
      ("livery", liveryId),
      ("class_id", classId),
      ("garage", garage),
      ("withdrawn", withdrawn),
      ("name", name),
      ("branding", branding),
      ("train_type", trainType?.toJson()),
      ("status", status?.toJson()),
      ("page_length", pageLength),
      ("offset", offset),
    ].where((x) => x.$2 != null);

    for (var x in parts.indexed) {
      query += x.$1 == 0 ? "?" : "&";
      query += "${x.$2.$1}=${Uri.encodeQueryComponent(x.$2.$2.toString())}";
    }

    final data = await Api().get("/trains$query");

    return ApiPaginationResponse<ApiTrain>.fromJson(data, ApiTrain.fromJson);
  }

  static Future<ApiTrain?> get(int id) async {
    final data = await Api().get("/trains/$id");

    if (data == null) {
      return null;
    }

    return ApiTrain.fromJson(data);
  }

  // static Future<int> create({
  //   int? operatorId,
  //   required String fleet,
  //   int? liveryId,
  //   int? tramTypeId,
  //   String? garage,
  //   bool withdrawn = false,
  //   String? name,
  //   String? branding,
  // }) async {
  //   final data = await Api().post("/trams", {
  //     "id": 0,
  //     "operator_id": operatorId,
  //     "fleet": fleet,
  //     "livery_id": liveryId,
  //     "tram_type_id": tramTypeId,
  //     "garage": garage,
  //     "withdrawn": withdrawn,
  //     "name": name,
  //     "branding": branding,
  //   });

  //   if (data is num) {
  //     return data.toInt();
  //   }

  //   if (data is Map && data["id"] is num) {
  //     return (data["id"] as num).toInt();
  //   }

  //   throw const FormatException(
  //     "Expected the create tram response to contain an ID.",
  //   );
  // }

  // static Future<void> delete(int id) async {
  //   await Api().delete("/trams/$id");
  // }

  // Future<void> updateTram({
  //   int? operatorId,
  //   String? fleet,
  //   int? liveryId,
  //   int? tramTypeId,
  //   String? garage,
  //   bool? withdrawn,
  //   String? name,
  //   String? branding,
  // }) async {
  //   await Api().patch("/trams/$id", {
  //     "operator_id": operatorId,
  //     "fleet": fleet,
  //     "livery_id": liveryId,
  //     "tram_type_id": tramTypeId,
  //     "garage": garage,
  //     "withdrawn": withdrawn,
  //     "name": name,
  //     "branding": branding,
  //   });
  // }

  // static Future<List<ApiTrain>> uploadCsv(String csvContents) async {
  //   final data = await Api().post("/trams/csv", {"csv": csvContents});

  //   if (data is! List) {
  //     throw const FormatException(
  //       "Expected the CSV preview response to contain a list of trams.",
  //     );
  //   }

  //   return data.map((json) => ApiTrain.fromJson(json)).toList();
  // }

  // static Future<int> bulkUpload(List<ApiTrain> trams) async {
  //   final data = await Api().post("/trams/bulk", {
  //     "trams": trams
  //         .map(
  //           (tram) => {
  //             "operator_id": tram.operatorId,
  //             "fleet": tram.fleet,
  //             "livery_id": tram.liveryId,
  //             "tram_type_id": tram.classId,
  //             "garage": tram.garage,
  //             "withdrawn": tram.withdrawn,
  //             "name": tram.name,
  //             "branding": tram.branding,
  //           },
  //         )
  //         .toList(),
  //   });

  //   if (data is! int) {
  //     throw const FormatException(
  //       "Expected the bulk upload response to contain the number of created trams.",
  //     );
  //   }

  //   return data;
  // }
}

enum ApiTrainType {
  locomotive,
  dieselMultipleUnit,
  electricMultipleUnit,
  biModalUnit,
  tramLightRail;

  int toJson() => switch (this) {
    ApiTrainType.locomotive => 1,
    ApiTrainType.dieselMultipleUnit => 2,
    ApiTrainType.electricMultipleUnit => 3,
    ApiTrainType.biModalUnit => 4,
    ApiTrainType.tramLightRail => 5,
  };

  static ApiTrainType fromJson(int value) => switch (value) {
    1 => ApiTrainType.locomotive,
    2 => ApiTrainType.dieselMultipleUnit,
    3 => ApiTrainType.electricMultipleUnit,
    4 => ApiTrainType.biModalUnit,
    5 => ApiTrainType.tramLightRail,
    _ => ApiTrainType.locomotive,
  };

  String get displayName => switch (this) {
    ApiTrainType.locomotive => 'Locomotive',
    ApiTrainType.dieselMultipleUnit => 'Diesel multiple unit',
    ApiTrainType.electricMultipleUnit => 'Electric multiple unit',
    ApiTrainType.biModalUnit => 'Bi-modal unit',
    ApiTrainType.tramLightRail => 'Tram / light rail',
  };
}

enum ApiTrainStatusType {
  inService,
  outOfService,
  stored,
  scrapped,
  testing,
  withdrawn,
  preserved,
  other,
  disbanded,
  exported;

  int toJson() => switch (this) {
    ApiTrainStatusType.inService => 1,
    ApiTrainStatusType.outOfService => 2,
    ApiTrainStatusType.stored => 3,
    ApiTrainStatusType.scrapped => 4,
    ApiTrainStatusType.testing => 5,
    ApiTrainStatusType.withdrawn => 6,
    ApiTrainStatusType.preserved => 7,
    ApiTrainStatusType.other => 8,
    ApiTrainStatusType.disbanded => 9,
    ApiTrainStatusType.exported => 10,
  };

  static ApiTrainStatusType fromJson(int value) => switch (value) {
    1 => ApiTrainStatusType.inService,
    2 => ApiTrainStatusType.outOfService,
    3 => ApiTrainStatusType.stored,
    4 => ApiTrainStatusType.scrapped,
    5 => ApiTrainStatusType.testing,
    6 => ApiTrainStatusType.withdrawn,
    7 => ApiTrainStatusType.preserved,
    8 => ApiTrainStatusType.other,
    9 => ApiTrainStatusType.disbanded,
    10 => ApiTrainStatusType.exported,
    _ => ApiTrainStatusType.other,
  };

  String get displayName => switch (this) {
    ApiTrainStatusType.inService => 'In service',
    ApiTrainStatusType.outOfService => 'Out of service',
    ApiTrainStatusType.stored => 'Stored',
    ApiTrainStatusType.scrapped => 'Scrapped',
    ApiTrainStatusType.testing => 'Testing',
    ApiTrainStatusType.withdrawn => 'Withdrawn',
    ApiTrainStatusType.preserved => 'Preserved',
    ApiTrainStatusType.other => 'Other',
    ApiTrainStatusType.disbanded => 'Disbanded',
    ApiTrainStatusType.exported => 'Exported',
  };
}
