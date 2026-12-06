import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:transportia/api/api.dart';
import 'package:transportia/api/meta.dart';
import 'package:transportia/api/user_stats.dart';

class ApiUser {
  final int id;

  final String email;
  final String username;

  final String? displayName;
  final String? bio;
  final String? profilePicture;

  final String passwordHash;

  final bool publicFavourites;
  final bool publicModels;

  final bool trustedUser;

  String? get pfp =>
      profilePicture == null ? null : "${ApiMeta.instance.cdn}/$profilePicture";

  ApiUser({
    required this.id,
    required this.email,
    required this.username,
    this.displayName,
    this.bio,
    required this.passwordHash,
    required this.trustedUser,
    required this.publicFavourites,
    required this.publicModels,
    this.profilePicture,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json["id"],
      email: json["email"],
      username: json["username"],
      displayName: json["display_name"],
      bio: json["bio"],
      profilePicture: json["profile_picture"],
      passwordHash: json["password_hash"],
      trustedUser: json["trusted_user"],
      publicFavourites: json["public_favourites"],
      publicModels: json["public_models"],
    );
  }

  static Future<(bool, String)> register(
    String username,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse("${Api().baseUrl}/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
      }),
    );

    return (
      response.statusCode >= 200 && response.statusCode < 300,
      response.body,
    );
  }

  static Future<(bool, String)> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("${Api().baseUrl}/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    return (
      response.statusCode >= 200 && response.statusCode < 300,
      response.body,
    );
  }

  Future<void> uploadProfilePicture(
    XFile file, {
    void Function(String file, double progress, int current, int max)?
    onProgress,
  }) async {
    // Use the Dio instance configured for your API.
    final dio = Dio(
      BaseOptions(baseUrl: Api().baseUrl, headers: Api().headers()),
    );

    onProgress?.call(file.name, 0, 0, 1);

    final bytes = await file.readAsBytes();

    final mimeType = lookupMimeType(
      file.name,
      headerBytes: bytes.take(12).toList(),
    );

    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: file.name,
        contentType: mimeType == null ? null : DioMediaType.parse(mimeType),
      ),
    });

    await dio.patch(
      '/users/$id/profile-picture',
      data: formData,
      onSendProgress: (sent, total) {
        if (total > 0) {
          final progress = (sent / total * 100).clamp(0.0, 100.0).toDouble();

          onProgress?.call(file.name, progress, 1, 1);
        }
      },
    );

    onProgress?.call(file.name, 100, 1, 1);
  }

  static Future<ApiUser> me() async {
    final response = await Api().get("/me");

    return ApiUser.fromJson(response);
  }

  static Future<List<ApiUser>> search(String query) async {
    final data = await Api().get(
      "/users?search=${Uri.encodeQueryComponent(query)}",
    );

    return (data as List).map((json) => ApiUser.fromJson(json)).toList();
  }

  Future<ApiUserStats> getStats() async {
    final data = await Api().get("/users/$id/stats");

    return ApiUserStats.fromJson(data);
  }

  static Future<ApiUser?> get(int id) async {
    final data = await Api().get("/users/$id");

    if (data == null) {
      return null;
    }

    return ApiUser.fromJson(data);
  }

  Future<void> update({
    String? username,
    bool? publicFavourites,
    bool? publicModels,
    PatchField<String> displayName = const PatchField.unset(),
    PatchField<String> bio = const PatchField.unset(),
  }) async {
    await Api().patch("/users/$id", {
      'username': ?username,
      'public_favourites': ?publicFavourites,
      'public_models': ?publicModels,
      if (displayName.isSet) 'display_name': displayName.value,
      if (bio.isSet) 'bio': bio.value,
    });
  }
}
