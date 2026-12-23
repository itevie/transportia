import 'package:dawn_ui_flutter/prompts/confirm.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:transportia/api/photo.dart';
import 'package:transportia/api/user.dart';
import 'package:transportia/main.dart';
import 'package:transportia/stores/current_user_store.dart';
import 'package:transportia/util/date.dart';
import 'package:transportia/widgets/pages/object/photo/exif.dart';
import 'package:transportia/widgets/pages/object/photo_details/bus.dart';
import 'package:transportia/widgets/pages/object/photo_details/model_bus.dart';
import 'package:transportia/widgets/pages/object/photo_details/train.dart';
import 'package:transportia/widgets/profile_picture.dart';
import 'package:transportia/widgets/prompts/todo.dart';
import 'package:transportia/widgets/util/panel.dart';
import 'package:transportia/widgets/util/shortcut_tooltip.dart';

class PhotoDetails extends StatefulWidget {
  final ApiPhoto photo;
  final bool isEditing;
  final void Function(bool) setEditing;
  final VoidCallback save;
  final VoidCallback reload;

  const PhotoDetails({
    super.key,
    required this.photo,
    required this.isEditing,
    required this.setEditing,
    required this.save,
    required this.reload,
  });

  @override
  State<PhotoDetails> createState() => PhotoDetailsState();
}

class PhotoDetailsState extends State<PhotoDetails> {
  final busPhotoBit = GlobalKey<BusPhotoDetailsBitState>();
  final tramPhotoBit = GlobalKey<TrainPhotoDetailsBitState>();
  final modelBusPhotoBit = GlobalKey<ModelBusPhotoDetailsBitState>();

  void save() async {
    if (widget.photo.photoType == PhotoType.bus) {
      busPhotoBit.currentState?.save();
    } else if (widget.photo.photoType == PhotoType.tram ||
        widget.photo.photoType == PhotoType.train) {
      tramPhotoBit.currentState?.save();
    } else if (widget.photo.photoType == PhotoType.modelBus) {
      modelBusPhotoBit.currentState?.save();
    }

    widget.save();
  }

  KeyEventResult handleKey(KeyEvent ev) {
    if (!widget.isEditing) return KeyEventResult.ignored;
    if (widget.photo.photoType == PhotoType.bus) {
      return busPhotoBit.currentState?.handleKey(ev) ?? KeyEventResult.ignored;
    } else if (widget.photo.photoType == PhotoType.train ||
        widget.photo.photoType == PhotoType.tram) {
      return tramPhotoBit.currentState?.handleKey(ev) ?? KeyEventResult.ignored;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<CurrentUserStore>();

    return Panel(
      child: Column(
        children: [
          Material(
            borderRadius: BorderRadius.circular(16),
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                context.go("/user/${widget.photo.author!.id}");
                // setAppPage(UserViewer(user: photo.author));
              },
              child: Row(
                children: [
                  ProfilePicture(
                    url: widget.photo.author?.pfp,
                    usage: ProfilePictureUsage.nextToName,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.photo.author!.displayName ??
                          widget.photo.author!.username,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (user.loggedIn && user.user!.id == widget.photo.author!.id)
                    widget.isEditing
                        ? Row(
                            children: [
                              IconButton(
                                key: Key("delete"),
                                onPressed: () async {
                                  final confirmation = await showConfirmPrompt(
                                    context,
                                    const Text("Confirm Deletion"),
                                    Text(
                                      "Are you sure you want to delete this photo? The photo and all it's details will be deleted and unrecoverable.",
                                    ),
                                  );

                                  if (!confirmation) return;

                                  await widget.photo.delete();

                                  if (lastUri != null) {
                                    context.go(lastUri!);
                                  } else {
                                    context.go("/photos");
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                              ),
                              shortcutTooltip(
                                context,
                                message: "Cancel",
                                shortcut: "esc",
                                child: IconButton(
                                  key: Key("cancel"),
                                  onPressed: () {
                                    widget.setEditing(false);
                                  },
                                  icon: const Icon(Icons.cancel),
                                ),
                              ),
                              shortcutTooltip(
                                context,
                                message: "Save",
                                shortcut: "s",
                                child: IconButton(
                                  onPressed: save,
                                  icon: const Icon(Icons.save),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              shortcutTooltip(
                                context,
                                message: "Edit",
                                shortcut: "e",
                                child: IconButton(
                                  key: Key("edit"),
                                  onPressed: () {
                                    widget.setEditing(true);
                                  },
                                  icon: const Icon(Icons.edit),
                                ),
                              ),
                            ],
                          ),
                ],
              ),
            ),
          ),

          const Divider(),

          if (widget.photo.photoType == PhotoType.bus)
            BusPhotoDetailsBit(
              key: busPhotoBit,
              photo: widget.photo,
              isEditing: widget.isEditing,
              cancelEdit: () {
                widget.setEditing(false);
                widget.reload();
              },
            ),
          if (widget.photo.photoType == PhotoType.tram ||
              widget.photo.photoType == PhotoType.train)
            TrainPhotoDetailsBit(
              key: tramPhotoBit,
              photo: widget.photo,
              isEditing: widget.isEditing,
              cancelEdit: () {
                widget.setEditing(false);
                widget.reload();
              },
            ),
          if (widget.photo.photoType == PhotoType.modelBus)
            ModelBusPhotoDetailsBit(
              key: modelBusPhotoBit,
              photo: widget.photo,
              isEditing: widget.isEditing,
              cancelEdit: () {
                widget.setEditing(false);
                widget.reload();
              },
            ),

          Spacer(),
          Row(
            children: [
              Text(formatIsoDate(widget.photo.createdAt)),
              Spacer(),
              IconButton(
                onPressed: () {
                  showExifDialoig(context, widget.photo);
                },
                icon: const Icon(Icons.camera_alt_outlined),
              ),
              IconButton(
                onPressed: () {
                  todo(context);
                },
                icon: const Icon(Icons.share),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
