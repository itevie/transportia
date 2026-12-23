import 'package:dawn_ui_flutter/prompts/prompts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/comment.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/photo_rating_response.dart';
import 'package:transportia/util/mobile.dart';
import 'package:transportia/widgets/pages/object/photo/desktop.dart';
import 'package:transportia/widgets/pages/object/photo/mobile.dart';
import 'package:transportia/widgets/prompts/photo_type.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/widgets/pages/object/photo_details/bus.dart';
import 'package:transportia/widgets/pages/object/photo_details/model_bus.dart';
import 'package:transportia/widgets/pages/object/photo_details/train.dart';
import 'package:transportia/widgets/util/toasts.dart';

class BusPhotoViewer extends StatefulWidget {
  final ApiPhoto photo;
  const BusPhotoViewer({super.key, required this.photo});

  @override
  State<BusPhotoViewer> createState() => _BusPhotoViewerState();
}

class _BusPhotoViewerState extends State<BusPhotoViewer> {
  late ApiPhoto photo;
  ApiPhotoRatingResponse? photoRating;
  bool mobileDrawerShown = false;
  ApiPhotoNavigation? navigation;

  final photoTitleEdit = TextEditingController();
  final photoDescriptionEdit = TextEditingController();

  final busPhotoBit = GlobalKey<BusPhotoDetailsBitState>();
  final tramPhotoBit = GlobalKey<TrainPhotoDetailsBitState>();
  final modelBusPhotoBit = GlobalKey<ModelBusPhotoDetailsBitState>();

  List<ApiComment> comments = [];

  bool isEditing = false;

  @override
  void initState() {
    super.initState();

    photo = widget.photo;

    // load(fetchPhoto: true);
    loadInit();
  }

  void loadInit() async {
    final loaded = await ApiPhoto.fetchAllDetails(photo.id);

    setState(() {
      comments = loaded.comments;
      photoRating = loaded.rating;
      photo = loaded.photo;
      navigation = loaded.nav;
    });
  }

  void load({
    bool fetchPhoto = false,
    bool fetchComments = false,
    bool fetchRating = false,
  }) async {
    if (fetchRating) {
      await loadRating();
    }

    if (fetchPhoto) {
      await loadPhoto();
    }

    if (fetchComments) {
      await loadComments();
    }
  }

  Future<void> loadComments() async {
    final comments = photo.commentThread == null
        ? null
        : await ApiComment.fetchByThread(photo.commentThread!);

    setState(() {
      if (comments != null) this.comments = comments;
    });
  }

  Future<void> loadRating() async {
    ApiPhotoRatingResponse? rating;
    if (context.read<CurrentUserStore>().loggedIn) {
      rating = await photo.getRating();
    }

    setState(() {
      if (rating != null) photoRating = rating;
    });
  }

  Future<void> loadPhoto() async {
    final photo = await ApiPhoto.fetch(this.photo.id);
    final navigation = await ApiPhoto.fetchNavigation(
      photo.id,
      photo.photoType,
    );

    setState(() {
      this.photo = photo;
      this.navigation = navigation;
      photoTitleEdit.text = photo.title;
      photoDescriptionEdit.text = photo.description ?? "";
    });
  }

  void save() async {
    if (photoTitleEdit.text != photo.title ||
        photoDescriptionEdit.text != (photo.description ?? "")) {
      await photo.updatePhoto(
        title: photoTitleEdit.text,
        description: photoDescriptionEdit.text,
      );
    }

    setState(() {
      isEditing = false;
    });

    load(fetchPhoto: true);
  }

  void changePhotoType() async {
    final photoType = await showPhotoTypePrompt(context: context);

    if (photoType == null) return;
    if (photoType == photo.photoType) {
      return showErrorToast(
        context,
        "Same same",
        "The selected photo type is the same as the photo's!",
      );
    }

    final confirm = await showConfirmPrompt(
      context,
      Text("Confirm type change"),
      Text(
        "Are you sure you want to change this photo's type? All details about bus, tram, etc will be removed (e.g. reg. fleet).",
      ),
    );

    if (!confirm) return;

    await photo.updatePhotoType(photoType);

    loadPhoto();
  }

  void next() async {
    if (navigation?.nextId == null) return;
    final photo = await ApiPhoto.fetch(navigation!.nextId!);
    changePhoto(photo);
  }

  void prev() async {
    if (navigation?.previousId == null) return;
    final photo = await ApiPhoto.fetch(navigation!.previousId!);
    changePhoto(photo);
  }

  void changePhoto(ApiPhoto photo) {
    setState(() {
      this.photo = photo;
    });

    loadInit();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    if (isMobile(context)) {
      return PhotoViewerMobile(
        photo: photo,
        reload: load,
        changePhotoType: changePhotoType,
        isEditing: isEditing,
        setEditing: (v) {
          setState(() {
            isEditing = v;
          });
        },
        save: save,
        photoTitleEdit: photoTitleEdit,
        photoDescriptionEdit: photoDescriptionEdit,
        photoRating: photoRating,
        updateRating: (v) {
          setState(() {
            photoRating = v;
          });
        },
        comments: comments,
      );
    }

    return PhotoViewerDesktop(
      photo: photo,
      reload: load,
      changePhotoType: changePhotoType,
      isEditing: isEditing,
      setEditing: (v) {
        setState(() {
          isEditing = v;
        });
      },
      save: save,
      photoTitleEdit: photoTitleEdit,
      photoDescriptionEdit: photoDescriptionEdit,
      photoRating: photoRating,
      updateRating: (v) {
        setState(() {
          photoRating = v;
        });
      },
      comments: comments,
      navigation: navigation,
      next: next,
      prev: prev,
    );

    // final sidePanel = PhotoDetails(
    //   photo: photo,
    //   isEditing: isEditing,
    //   setEditing: (v) {
    //     setState(() {
    //       isEditing = v;
    //     });
    //   },
    //   save: save,
    //   reload: loadPhoto,
    // );

    // final title = [
    //   isEditing
    //       ? Expanded(
    //           child: TextField(
    //             controller: photoTitleEdit,
    //             decoration: const InputDecoration(hintText: 'Photo Title...'),
    //           ),
    //         )
    //       : Expanded(
    //           child: Text(
    //             photo.title.isEmpty ? photo.fileName : photo.title,
    //             overflow: TextOverflow.ellipsis,
    //             maxLines: 1,
    //             style: const TextStyle(fontWeight: FontWeight.bold),
    //           ),
    //         ),
    // ];

    // final description = isEditing
    //     ? TextField(
    //         maxLines: 3,
    //         controller: photoDescriptionEdit,
    //         decoration: InputDecoration(hintText: "Photo Description..."),
    //       )
    //     : photo.description != null
    //     ? Text(photo.description!)
    //     : SizedBox.shrink();

    // if (isMobile(context)) {
    //   final mobileHeader = Row(
    //     children: [
    //       Expanded(child: Row(children: [...title])),
    //       PhotoTypeBadge(photoType: photo.photoType, onTap: changePhotoType),
    //       const SizedBox(width: 4),
    //       IconButton(
    //         tooltip: 'Photo details',
    //         onPressed: () {
    //           setState(() {
    //             mobileDrawerShown = !mobileDrawerShown;
    //           });
    //         },
    //         icon: Icon(mobileDrawerShown ? Icons.close : Icons.info_outline),
    //       ),
    //     ],
    //   );

    //   final mobileRating = Row(
    //     children: [
    //       Expanded(
    //         child: photoRating == null
    //             ? StarRating(
    //                 averageRating: 0,
    //                 userRating: 0,
    //                 removeRating: () {},
    //                 setRating: (_) {},
    //               )
    //             : StarRating(
    //                 averageRating: photoRating!.averageRating,
    //                 userRating: photoRating!.rating,
    //                 removeRating: () async {
    //                   final response = await widget.photo.deleteRating();
    //                   setState(() {
    //                     photoRating = response;
    //                   });
    //                 },
    //                 setRating: (rating) async {
    //                   final response = await widget.photo.setRating(rating);
    //                   setState(() {
    //                     photoRating = response;
    //                   });
    //                 },
    //               ),
    //       ),
    //       const SizedBox(width: 8),
    //       FavouriteButton(
    //         type: FavouriteType.photo,
    //         id: photo.id.toString(),
    //         isFavourited: photo.isFavourited,
    //         onChanged: () async => load(fetchPhoto: true),
    //       ),
    //     ],
    //   );

    //   if (mobileDrawerShown) {
    //     return Padding(
    //       padding: const EdgeInsets.all(12),
    //       child: Column(
    //         mainAxisSize: MainAxisSize.min,
    //         children: [
    //           Row(
    //             children: [
    //               const Icon(Icons.info_outline),
    //               const SizedBox(width: 10),
    //               const Expanded(
    //                 child: Text(
    //                   'Photo details',
    //                   style: TextStyle(
    //                     fontSize: 18,
    //                     fontWeight: FontWeight.bold,
    //                   ),
    //                 ),
    //               ),
    //               IconButton(
    //                 tooltip: 'Close details',
    //                 onPressed: () {
    //                   setState(() {
    //                     mobileDrawerShown = false;
    //                   });
    //                 },
    //                 icon: const Icon(Icons.close),
    //               ),
    //             ],
    //           ),
    //           const Divider(),
    //           IntrinsicHeight(child: sidePanel),
    //         ],
    //       ),
    //     );
    //   }

    //   return SingleChildScrollView(
    //     padding: const EdgeInsets.all(16),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.stretch,
    //       children: [
    //         mobileHeader,
    //         const SizedBox(height: 12),

    //         // Photo
    //         GestureDetector(
    //           onTap: () {
    //             showDialog(
    //               context: context,
    //               barrierColor: Colors.black,
    //               barrierDismissible: true,
    //               builder: (context) => Dialog.fullscreen(
    //                 backgroundColor: Colors.black,
    //                 child: Stack(
    //                   children: [
    //                     Center(
    //                       child: InteractiveViewer(
    //                         minScale: 1,
    //                         maxScale: 6,
    //                         child: Image.network(photo.originalSize()),
    //                       ),
    //                     ),
    //                     Positioned(
    //                       top: 16,
    //                       right: 16,
    //                       child: IconButton(
    //                         onPressed: () => Navigator.pop(context),
    //                         icon: const Icon(Icons.close, color: Colors.white),
    //                         iconSize: 28,
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //             );
    //           },
    //           child: ClipRRect(
    //             borderRadius: BorderRadius.circular(12),
    //             child: SizedBox(
    //               width: double.infinity,
    //               height: height / 2.5,
    //               child: ProgressivePhotoImage(
    //                 thumbnailWidth: 200,
    //                 imageUrl: (width) => photo.withSize(width),
    //               ),
    //             ),
    //           ),
    //         ),

    //         const SizedBox(height: 12),

    //         // Photo description
    //         // if (description is! SizedBox)
    //         Card(
    //           margin: EdgeInsets.zero,
    //           child: Padding(
    //             padding: const EdgeInsets.all(12),
    //             child: Column(
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 const SubText('©️ Your Mom'),
    //                 const SizedBox(height: 4),
    //                 description,
    //               ],
    //             ),
    //           ),
    //         ),

    //         const SizedBox(height: 12),

    //         // Rating and actions
    //         Card(
    //           margin: EdgeInsets.zero,
    //           child: Padding(
    //             padding: const EdgeInsets.symmetric(
    //               horizontal: 12,
    //               vertical: 4,
    //             ),
    //             child: mobileRating,
    //           ),
    //         ),

    //         const SizedBox(height: 16),

    //         // Comments
    //         if (widget.photo.commentThread != null) ...[
    //           const Text(
    //             'Comments',
    //             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    //           ),
    //           const SizedBox(height: 8),
    //           CommentThread(
    //             threadId: widget.photo.commentThread!,
    //             comments: comments,
    //             onChange: () => load(),
    //           ),
    //         ],
    //       ],
    //     ),
    //   );
    // }

    // return SingleChildScrollView(
    //   child: Padding(
    //     padding: const EdgeInsets.all(16),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.stretch,
    //       children: [
    //         GestureDetector(
    //           onTap: () {
    //             showDialog(
    //               context: context,
    //               barrierColor: Colors.black,
    //               barrierDismissible: true,
    //               builder: (context) => Dialog.fullscreen(
    //                 backgroundColor: Colors.black,
    //                 child: Stack(
    //                   children: [
    //                     Center(
    //                       child: InteractiveViewer(
    //                         minScale: 1,
    //                         maxScale: 6,
    //                         child: Image.network(photo.originalSize()),
    //                       ),
    //                     ),
    //                     Positioned(
    //                       top: 16,
    //                       right: 16,
    //                       child: IconButton(
    //                         onPressed: () => Navigator.pop(context),
    //                         icon: const Icon(Icons.close, color: Colors.white),
    //                         iconSize: 28,
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //             );
    //           },
    //           child: ConstrainedBox(
    //             constraints: BoxConstraints(maxHeight: height * 0.75),
    //             child: IntrinsicHeight(
    //               child: Row(
    //                 crossAxisAlignment: CrossAxisAlignment.stretch,
    //                 children: [
    //                   Expanded(
    //                     child: ProgressivePhotoImage(
    //                       thumbnailWidth: 200,
    //                       imageUrl: (width) => photo.withSize(width),
    //                     ),
    //                   ),

    //                   const SizedBox(width: seperatorPadding),

    //                   SizedBox(width: 250, child: sidePanel),
    //                 ],
    //               ),
    //             ),
    //           ),
    //         ),

    //         const SizedBox(height: 16),

    //         Row(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             Expanded(
    //               child: Column(
    //                 mainAxisAlignment: MainAxisAlignment.start,
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   Row(
    //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                     children: [...title],
    //                   ),

    //                   description,
    //                 ],
    //               ),
    //             ),
    //             const SizedBox(width: 8),
    //             Row(
    //               children: [
    //                 PhotoTypeBadge(
    //                   photoType: photo.photoType,
    //                   onTap: changePhotoType,
    //                 ),

    //                 const SizedBox(width: 8),

    //                 photoRating == null
    //                     ? StarRating(
    //                         averageRating: 0,
    //                         userRating: 0,
    //                         removeRating: () {},
    //                         setRating: (_) {},
    //                       )
    //                     : StarRating(
    //                         averageRating: photoRating!.averageRating,
    //                         userRating: photoRating!.rating,
    //                         removeRating: () async {
    //                           final response = await widget.photo
    //                               .deleteRating();

    //                           setState(() {
    //                             photoRating = response;
    //                           });
    //                         },
    //                         setRating: (int rating) async {
    //                           final response = await widget.photo.setRating(
    //                             rating,
    //                           );

    //                           setState(() {
    //                             photoRating = response;
    //                           });
    //                         },
    //                       ),

    //                 const SizedBox(width: 8),

    //                 FavouriteButton(
    //                   type: FavouriteType.photo,
    //                   id: photo.id.toString(),
    //                   isFavourited: photo.isFavourited,
    //                   onChanged: () async => load(fetchPhoto: true),
    //                 ),
    //               ],
    //             ),
    //           ],
    //         ),
    //         if (widget.photo.commentThread != null) ...[
    //           const SizedBox(height: 8),
    //           CommentThread(
    //             threadId: widget.photo.commentThread!,
    //             comments: comments,
    //             onChange: () => load(),
    //           ),
    //         ],
    //       ],
    //     ),
    //   ),
    // );
  }
}
