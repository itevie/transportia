import 'package:transportia/api/bt_livery.dart';
import 'package:transportia/api/bt_vehicle.dart';
import 'package:transportia/api/bt_vehicle_type.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/train.dart';
import 'package:transportia/api/train_livery.dart';
import 'package:transportia/api/train_operator.dart';
import 'package:transportia/api/train_class.dart';
import 'package:transportia/api/tx_line.dart';
import 'package:transportia/api/tx_operator.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/routing.dart';

class SearchFilters {
  String? query;

  ApiBtLivery? livery;
  ApiTrainLivery? tramLivery;

  ApiBtVehicleType? vehicleType;
  ApiTrainClass? tramClass;

  ApiTxOperator? operator;
  ApiTrainOperator? trainOperator;

  ApiBtVehicle? vehicle;
  ApiTrain? train;

  ApiTrainType? trainType;
  ApiTrainStatusType? trainStatus;

  ApiTxLine? route;

  ApiUser? author;

  String? tramAnnouncementGroup;

  bool? withdrawn;
  bool? electric;
  bool? doubleDecker;
  bool? coach;
  bool? demonstrator;
  bool? openTop;
  bool? trainingVehicle;
  bool? hasImage;
  bool? vehicleMatched;

  String? unique;
  String? photoUniqueFilter;

  int offset = 0;
  PhotoOrderBy? orderBy;
  PhotoType? photoType;

  SearchFilters({
    this.query,
    this.livery,
    this.tramLivery,
    this.vehicleType,
    this.tramClass,
    this.operator,
    this.trainOperator,
    this.vehicle,
    this.train,
    this.trainType,
    this.trainStatus,
    this.route,
    this.author,
    this.tramAnnouncementGroup,
    this.withdrawn,
    this.electric,
    this.doubleDecker,
    this.coach,
    this.demonstrator,
    this.openTop,
    this.trainingVehicle,
    this.hasImage,
    this.vehicleMatched,
    this.unique,
    this.photoUniqueFilter,
    this.offset = 0,
    this.orderBy,
    this.photoType,
  });

  void clear() {
    query = null;
    livery = null;
    tramLivery = null;
    vehicleType = null;
    tramClass = null;
    operator = null;
    trainOperator = null;
    train = null;
    vehicle = null;
    route = null;

    trainStatus = null;
    trainType = null;

    author = null;

    withdrawn = null;
    electric = null;
    doubleDecker = null;
    coach = null;
    demonstrator = null;
    openTop = null;
    trainingVehicle = null;
    hasImage = null;
    vehicleMatched = null;

    unique = null;
    photoUniqueFilter = null;

    tramAnnouncementGroup = null;

    offset = 0;
  }

  static Future<SearchFilters> fromQueryString(Map<String, String> q) async {
    var filters = SearchFilters();

    bool has(String key) {
      return q.containsKey(key);
    }

    if (has("q")) {
      filters.query = q["q"];
    }

    if (has("livery_id")) {
      filters.livery = await getOptionalLivery(q["livery_id"]);
    }

    if (has("vehicle_type_id")) {
      filters.vehicleType = await getOptionalVehicleType(q["vehicle_type_id"]);
    }

    if (has("vehicle_id")) {
      filters.vehicle = await getOptionalVehicle(q["vehicle_id"]);
    }

    if (has("operator_id")) {
      filters.operator = await getOptionalOperator(q["operator_id"]);
    }

    if (has("line_id")) {
      filters.route = await getOptionalLine(q["line_id"]);
    }

    if (has("author_id")) {
      filters.author = await getOptionalUser(q["author_id"]);
    }

    if (has("electric")) {
      filters.electric = getOptionalBool(q["electric"]);
    }

    if (has("double_decker")) {
      filters.doubleDecker = getOptionalBool(q["double_decker"]);
    }

    if (has("coach")) {
      filters.coach = getOptionalBool(q["coach"]);
    }

    if (has("withdrawn")) {
      filters.withdrawn = getOptionalBool(q["withdrawn"]);
    }

    if (has("has_image")) {
      filters.hasImage = getOptionalBool(q["has_image"]);
    }

    if (has("offset")) {
      filters.offset = getOptionalInt(q["offset"]) ?? 0;
    }

    return filters;
  }

  Map<String, String> toQueryString() {
    final params = <String, String>{};

    void add(String key, Object? value) {
      if (value != null) {
        params[key] = value.toString();
      }
    }

    add('query', query);

    add('livery_id', livery?.id);
    add('tram_livery_id', tramLivery?.id);

    add('vehicle_type_id', vehicleType?.id);
    add('tram_type_id', tramClass?.id);

    add('operator_id', operator?.id);
    add('tram_operator_id', trainOperator?.id);

    add('vehicle_id', vehicle?.id);
    add('tram_id', train?.id);

    add('route_id', route?.txId);
    add('author_id', author?.id);

    add("tram_announcement_group", tramAnnouncementGroup);

    add('withdrawn', withdrawn);
    add('electric', electric);
    add('double_decker', doubleDecker);
    add('coach', coach);
    add('demonstrator', demonstrator);
    add('open_top', openTop);
    add('training_vehicle', trainingVehicle);
    add('has_image', hasImage);
    add('vehicle_matched', vehicleMatched);

    add('unique', unique);

    add('offset', offset);

    return params;
  }
}
