import 'package:flutter/material.dart';
import 'package:transportia/api/comment.dart';
import 'package:transportia/api/favourites.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/photo_rating_response.dart';
import 'package:transportia/theme.dart';
import 'package:transportia/widgets/comment_thread.dart';
import 'package:transportia/widgets/favourite_icon.dart';
import 'package:transportia/widgets/pages/object/photo/details.dart';
import 'package:transportia/widgets/star_rating.dart';
import 'package:transportia/widgets/util/photo_type_badge.dart';
import 'package:transportia/widgets/util/progressive_photo.dart';

class PhotoViewerDesktop extends StatefulWidget {
  final ApiPhoto photo;
  final void Function({bool fetchPhoto}) reload;
  final VoidCallback changePhotoType;
  final bool isEditing;
  final void Function(bool) setEditing;
  final VoidCallback save;
  final TextEditingController photoTitleEdit;
  final TextEditingController photoDescriptionEdit;
  final ApiPhotoRatingResponse? photoRating;
  final void Function(ApiPhotoRatingResponse) updateRating;
  final List<ApiComment> comments;
  final ApiPhotoNavigation? navigation;
  final VoidCallback next;
  final VoidCallback prev;

  const PhotoViewerDesktop({
    super.key,
    required this.photo,
    required this.reload,
    required this.changePhotoType,
    required this.isEditing,
    required this.setEditing,
    required this.save,
    required this.photoTitleEdit,
    required this.photoDescriptionEdit,
    this.photoRating,
    required this.updateRating,
    required this.comments,
    this.navigation,
    required this.next,
    required this.prev,
  });

  @override
  State<PhotoViewerDesktop> createState() => _PhotoViewerDesktopState();
}

class _PhotoViewerDesktopState extends State<PhotoViewerDesktop> {
  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  barrierColor: Colors.black,
                  barrierDismissible: true,
                  builder: (context) => Dialog.fullscreen(
                    backgroundColor: Colors.black,
                    child: Stack(
                      children: [
                        Center(
                          child: InteractiveViewer(
                            minScale: 1,
                            maxScale: 6,
                            child: Image.network(widget.photo.originalSize()),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: Colors.white),
                            iconSize: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: height * 0.75),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ProgressivePhotoImage(
                          thumbnailWidth: 200,
                          imageUrl: (width) => widget.photo.withSize(width),
                        ),
                      ),

                      const SizedBox(width: seperatorPadding),

                      SizedBox(
                        width: 250,
                        child: PhotoDetails(
                          key: ValueKey(widget.photo.id),
                          photo: widget.photo,
                          isEditing: widget.isEditing,
                          setEditing: widget.setEditing,
                          save: widget.save,
                          reload: widget.reload,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: widget.isEditing
                                ? TextField(
                                    controller: widget.photoTitleEdit,
                                    decoration: const InputDecoration(
                                      hintText: 'Photo Title...',
                                    ),
                                  )
                                : Text(
                                    widget.photo.title.isEmpty
                                        ? widget.photo.fileName
                                        : widget.photo.title,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),

                          IconButton(
                            tooltip: "Previous photo",
                            onPressed: widget.navigation?.previousId == null
                                ? null
                                : () {
                                    widget.prev();
                                  },
                            icon: const Icon(Icons.chevron_left),
                          ),
                          IconButton(
                            tooltip: "Next photo",
                            onPressed: widget.navigation?.nextId == null
                                ? null
                                : () {
                                    widget.next();
                                  },
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),

                      widget.isEditing
                          ? TextField(
                              maxLines: 3,
                              controller: widget.photoDescriptionEdit,
                              decoration: InputDecoration(
                                hintText: "Photo Description...",
                              ),
                            )
                          : widget.photo.description != null
                          ? Text(widget.photo.description!)
                          : SizedBox.shrink(),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    PhotoTypeBadge(
                      photoType: widget.photo.photoType,
                      onTap: widget.changePhotoType,
                    ),

                    const SizedBox(width: 8),

                    widget.photoRating == null
                        ? StarRating(
                            averageRating: 0,
                            userRating: 0,
                            removeRating: () {},
                            setRating: (_) {},
                          )
                        : StarRating(
                            averageRating: widget.photoRating!.averageRating,
                            userRating: widget.photoRating!.rating,
                            removeRating: () async {
                              final response = await widget.photo
                                  .deleteRating();

                              widget.updateRating(response);
                            },
                            setRating: (int rating) async {
                              final response = await widget.photo.setRating(
                                rating,
                              );
                              widget.updateRating(response);
                            },
                          ),

                    const SizedBox(width: 8),

                    FavouriteButton(
                      type: FavouriteType.photo,
                      id: widget.photo.id.toString(),
                      isFavourited: widget.photo.isFavourited,
                      onChanged: () async => widget.reload(fetchPhoto: true),
                    ),
                  ],
                ),
              ],
            ),
            if (widget.photo.commentThread != null) ...[
              const SizedBox(height: 8),
              CommentThread(
                threadId: widget.photo.commentThread!,
                comments: widget.comments,
                onChange: () => widget.reload(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
