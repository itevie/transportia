import 'package:transportia/api/api.dart';
import 'package:transportia/api/paginated_response.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/api/train_livery.dart';
import 'package:transportia/api/train_class.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/constants.dart';

class ApiTrainPhotoDetails {
  final int photoId;

  final int id;
  final int? matchedVehicleId;
  final ApiTrain? matchedVehicle;
  final bool overrideMatch;
  final String? fleet;
  final int? liveryId;
  final ApiTrainLivery? livery;
  final int? classId;
  final ApiTrainClass? classObj;
  final int? operatorId;
  final ApiTrainOperator? operator;

  String? get dFleet => overrideMatch
      ? (fleet ?? matchedVehicle?.fleet)
      : (matchedVehicle?.fleet ?? fleet);

  ApiTrainLivery? get dLivery => overrideMatch
      ? (livery ?? matchedVehicle?.livery)
      : (matchedVehicle?.livery ?? livery);

  ApiTrainClass? get dVehicleType => overrideMatch
      ? (classObj ?? matchedVehicle?.classObj)
      : (matchedVehicle?.classObj ?? classObj);

  ApiTrainOperator? get dOperator => overrideMatch
      ? (operator ?? matchedVehicle?.operator)
      : (matchedVehicle?.operator ?? operator);

  ApiTrainPhotoDetails({
    required this.id,
    required this.matchedVehicleId,
    required this.matchedVehicle,
    required this.overrideMatch,
    required this.fleet,
    required this.liveryId,
    required this.livery,
    required this.classId,
    required this.classObj,
    required this.operatorId,
    required this.operator,
    required this.photoId,
  });

  factory ApiTrainPhotoDetails.fromJson(
    Map<String, dynamic> json,
    int photoId,
  ) {
    return ApiTrainPhotoDetails(
      photoId: photoId,
      id: json["id"],
      matchedVehicleId: json["matched_vehicle_id"],
      matchedVehicle: json["matched_vehicle"] == null
          ? null
          : ApiTrain.fromJson(json["matched_vehicle"]),
      overrideMatch: json["override_match"],
      fleet: json["fleet"],
      liveryId: json["livery_id"],
      livery: json["livery"] == null
          ? null
          : ApiTrainLivery.fromJson(json["livery"]),
      classId: json["class_id"],
      classObj: json["class_obj"] == null
          ? null
          : ApiTrainClass.fromJson(json["class_obj"]),
      operatorId: json["operator_id"],
      operator: json["operator"] == null
          ? null
          : ApiTrainOperator.fromJson(json["operator"]),
    );
  }

  static Future<ApiPaginationResponse<ApiPhoto>> fetchAll(
    bool isTram, {
    int? id,
    int? authorId,
    String? title,
    String? description,
    String? search,
    String? tdFleet,
    int? tdLiveryId,
    int? tdClassId,
    int? tdOperatorId,
    int? tdVehicleId,
    bool? tdHasMatchedVehicle,
    String? unique,
    int? pageLength = pageSize,
    PhotoOrderBy? orderBy,
    int? offset,
  }) async {
    String query = "";

    var parts = [
      ("id", id?.toString()),
      ("author_id", authorId?.toString()),
      (
        "photo_type",
        (isTram ? PhotoType.tram : PhotoType.train).value.toString(),
      ),
      ("title", title),
      ("description", description),
      ("unique", unique),
      ("search", search),
      ("td_fleet", tdFleet),
      ("td_livery_id", tdLiveryId?.toString()),
      ("td_vehicle_type_id", tdClassId?.toString()),
      ("td_operator_id", tdOperatorId?.toString()),
      ("td_vehicle_id", tdVehicleId?.toString()),
      ("td_has_matched_vehicle", tdHasMatchedVehicle?.toString()),
      ("page_length", pageLength?.toString()),
      ("order_by", orderBy?.toJson()),
      ("offset", offset?.toString()),
    ].where((x) => x.$2 != null);

    for (var x in parts.indexed) {
      query += x.$1 == 0 ? "?" : "&";
      query += "${x.$2.$1}=${Uri.encodeQueryComponent(x.$2.$2!)}";
    }

    final data = await Api().get("/photos$query");

    return ApiPaginationResponse<ApiPhoto>.fromJson(data, ApiPhoto.fromJson);
  }

  Future<void> updateDetails({
    int? matchedVehicleId,
    bool? overrideMatch,
    String? fleet,
    int? liveryId,
    int? classId,
    int? operatorId,
  }) async {
    final body = <String, dynamic>{};

    // if (matchedVehicleId != null) {
    body["matched_vehicle_id"] = matchedVehicleId;
    // }

    if (overrideMatch != null) {
      body["override_match"] = overrideMatch;
    }

    // if (fleet != null) {
    body["fleet"] = fleet;
    // }

    // if (liveryId != null) {
    body["livery_id"] = liveryId;
    // }

    // if (vehicleTypeId != null) {
    body["class_id"] = classId;
    // }

    // if (operatorId != null) {
    body["operator_id"] = operatorId;
    // }

    await Api().patch("/photos/$photoId/train-details", body);
  }
}
