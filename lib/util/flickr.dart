import 'dart:convert';

import 'package:transportia/api/api.dart';

class FlickrPhoto {
  final String title;
  final String imageUrl;
  final String link;

  FlickrPhoto({
    required this.title,
    required this.imageUrl,
    required this.link,
  });

  factory FlickrPhoto.fromJson(Map<String, dynamic> json) {
    return FlickrPhoto(
      title: json['title'] ?? '',
      imageUrl: json['media']['m'],
      link: json['link'],
    );
  }
}

Future<List<FlickrPhoto>> fetchFlickrByTags(String tags) async {
  final response = await Api().get(
    '/flickr?tags=${Uri.encodeQueryComponent(tags)}',
  );

  final items = response['items'] as List;

  return items.map((e) => FlickrPhoto.fromJson(e)).toList();
}
