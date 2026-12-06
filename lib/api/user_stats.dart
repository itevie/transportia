class ApiUserStats {
  final int photoCount;
  final int busPhotoCount;
  final int tramPhotoCount;
  final int modelBusPhotoCount;
  final int modelBusOwnershipCount;
  final int favouriteCount;

  const ApiUserStats({
    required this.photoCount,
    required this.busPhotoCount,
    required this.tramPhotoCount,
    required this.modelBusPhotoCount,
    required this.modelBusOwnershipCount,
    required this.favouriteCount,
  });

  factory ApiUserStats.fromJson(Map<String, dynamic> json) {
    return ApiUserStats(
      photoCount: json['photo_count'] as int,
      busPhotoCount: json['bus_photo_count'] as int,
      tramPhotoCount: json['tram_photo_count'] as int,
      modelBusPhotoCount: json['model_bus_photo_count'] as int,
      modelBusOwnershipCount: json['model_bus_ownership_count'] as int,
      favouriteCount: json['favourite_count'] as int,
    );
  }
}
