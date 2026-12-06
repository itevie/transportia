import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/util/mobile.dart';
import 'package:transportia/widgets/object/photo_image_card.dart';
import 'package:transportia/widgets/util/panel_with_header.dart';
import 'package:transportia/widgets/util/progressive_photo.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ApiPhoto? photo;

  @override
  void initState() {
    super.initState();

    load();
  }

  void load() async {
    final photo = await ApiPhoto.fetch(6);

    setState(() {
      this.photo = photo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            SizedBox(
              width: double.infinity,
              height: MediaQuery.sizeOf(context).height / 4,
              child: photo == null
                  ? Container()
                  : ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                      child: ProgressivePhotoImage(
                        fit: BoxFit.cover,
                        imageUrl: (width) => photo!.withSize(width),
                      ),
                    ),
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: Text(
                "This weeks photo\nby ${photo!.author!.username}",
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                  fontSize: 12,

                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 4,
                      offset: Offset(3, 3),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 20,
              child: Column(
                children: [
                  IconButton(
                    tooltip: "View photo",
                    onPressed: () {},
                    icon: Icon(Icons.open_in_new, color: Colors.white),
                  ),
                  IconButton(
                    tooltip: "Favourite this photo",
                    onPressed: () {},
                    icon: Icon(Icons.favorite, color: Colors.white),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              bottom: 20,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Transportia",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black,
                          blurRadius: 4,
                          offset: Offset(3, 3),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: isMobile(context) ? 200 : 350,
                    child: Text(
                      isMobile(context)
                          ? "Welcome to Transportia, a place for transport enthusiasts to come together."
                          : "Welcome to Transportia, a place for transport enthusiasts to come together. Discover and share photography, explore bus and tram fleets, browse model bus collections, and much more.",
                      style: TextStyle(
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 4,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(children: [Text("Activity Feed")]),
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: 300,
                    child: Column(
                      children: [
                        PanelWithHeader(
                          title: "Daily Photo",
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 325,
                                maxHeight: 200,
                              ),
                              child: BusPhotoImageCard(photo: photo!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        PanelWithHeader(
                          title: "Explore",
                          child: Column(
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  context.go("/test");
                                },
                                child: Text("hi"),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
