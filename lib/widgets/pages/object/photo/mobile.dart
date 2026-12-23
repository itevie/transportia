import 'package:flutter/material.dart';
import 'package:transportia/api/comment.dart';
import 'package:transportia/api/favourites.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/photo_rating_response.dart';
import 'package:transportia/widgets/comment_thread.dart';
import 'package:transportia/widgets/favourite_icon.dart';
import 'package:transportia/widgets/pages/object/photo/details.dart';
import 'package:transportia/widgets/star_rating.dart';
import 'package:transportia/widgets/util/photo_type_badge.dart';
import 'package:transportia/widgets/util/progressive_photo.dart';
import 'package:transportia/widgets/util/sub_text.dart';

class PhotoViewerMobile extends StatefulWidget {
  final ApiPhoto photo;
  final void Function({bool fetchPhoto, bool fetchComments, bool fetchRating})
  reload;
  final VoidCallback changePhotoType;
  final bool isEditing;
  final void Function(bool) setEditing;
  final VoidCallback save;
  final TextEditingController photoTitleEdit;
  final TextEditingController photoDescriptionEdit;
  final ApiPhotoRatingResponse? photoRating;
  final void Function(ApiPhotoRatingResponse) updateRating;
  final List<ApiComment> comments;

  const PhotoViewerMobile({
    super.key,
    required this.photo,
    required this.reload,
    required this.changePhotoType,
    required this.isEditing,
    required this.setEditing,
    required this.save,
    required this.photoTitleEdit,
    required this.photoDescriptionEdit,
    required this.photoRating,
    required this.updateRating,
    required this.comments,
  });

  @override
  State<PhotoViewerMobile> createState() => _PhotoViewerMobileState();
}

class _PhotoViewerMobileState extends State<PhotoViewerMobile> {
  bool mobileDrawerShown = false;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    if (mobileDrawerShown) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Photo details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Close details',
                  onPressed: () {
                    setState(() {
                      mobileDrawerShown = false;
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            IntrinsicHeight(
              child: PhotoDetails(
                photo: widget.photo,
                isEditing: widget.isEditing,
                setEditing: widget.setEditing,
                save: widget.save,
                reload: widget.reload,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    widget.isEditing
                        ? Expanded(
                            child: TextField(
                              controller: widget.photoTitleEdit,
                              decoration: const InputDecoration(
                                hintText: 'Photo Title...',
                              ),
                            ),
                          )
                        : Expanded(
                            child: Text(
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
                  ],
                ),
              ),
              PhotoTypeBadge(
                photoType: widget.photo.photoType,
                onTap: widget.changePhotoType,
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Photo details',
                onPressed: () {
                  setState(() {
                    mobileDrawerShown = !mobileDrawerShown;
                  });
                },
                icon: Icon(
                  mobileDrawerShown ? Icons.close : Icons.info_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Photo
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: double.infinity,
                height: height / 2.5,
                child: ProgressivePhotoImage(
                  thumbnailWidth: 200,
                  imageUrl: (width) => widget.photo.withSize(width),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Photo description
          // if (description is! SizedBox)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SubText('©️ '),
                  const SizedBox(height: 4),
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
          ),

          const SizedBox(height: 12),

          // Rating and actions
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: widget.photoRating == null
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
                            setRating: (rating) async {
                              final response = await widget.photo.setRating(
                                rating,
                              );
                              widget.updateRating(response);
                            },
                          ),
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
            ),
          ),

          const SizedBox(height: 16),

          // Comments
          if (widget.photo.commentThread != null) ...[
            const Text(
              'Comments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            CommentThread(
              threadId: widget.photo.commentThread!,
              comments: widget.comments,
              onChange: () => widget.reload(fetchComments: true),
            ),
          ],
        ],
      ),
    );
  }
}
