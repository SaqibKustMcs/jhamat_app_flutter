import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:io';
import 'dart:typed_data';
import '../../../View/Widgets/imagePickerActionSheet.dart';
import 'community_controller.dart';
import 'models/post_model.dart';

class EditPostScreen extends StatefulWidget {
  final PostModel post;

  const EditPostScreen({super.key, required this.post});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final CommunityController controller = Get.find<CommunityController>();
  final TextEditingController contentController = TextEditingController();
  final TextEditingController questionController = TextEditingController();
  final List<TextEditingController> pollOptionControllers = [];
  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, Uint8List?> _videoThumbnails = {};
  bool _hasNewMedia = false;

  @override
  void initState() {
    super.initState();
    _initializeWithPostData();
  }

  void _initializeWithPostData() {
    // Set content
    contentController.text = widget.post.content ?? '';

    // Set post type
    controller.setPostType(widget.post.type);

    // Set media if exists
    if (widget.post.mediaUrls != null && widget.post.mediaUrls!.isNotEmpty) {
      controller.selectedMediaUrls.value = widget.post.mediaUrls!;
    }

    // Set poll data if it's a poll post
    if (widget.post.type == PostType.poll) {
      questionController.text = widget.post.question ?? '';
      if (widget.post.pollOptions != null && widget.post.pollOptions!.isNotEmpty) {
        for (var option in widget.post.pollOptions!) {
          final optionController = TextEditingController(text: option.text);
          pollOptionControllers.add(optionController);
        }
      } else {
        // Initialize with 2 empty options if no options exist
        for (int i = 0; i < 2; i++) {
          pollOptionControllers.add(TextEditingController());
        }
      }
    }
  }

  @override
  void dispose() {
    contentController.dispose();
    questionController.dispose();
    for (var controller in pollOptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.close, color: darkGrey.value),
        ),
        title: Text(
          'Edit Post',
          style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // _buildPostTypeInfo(),
                    // const SizedBox(height: 20),
                    _buildContentSection(),
                    const SizedBox(height: 20),
                    if (controller.selectedPostType.value == PostType.poll) _buildPollSection(),
                    if (controller.selectedPostType.value == PostType.image || controller.selectedPostType.value == PostType.video) _buildMediaSection(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomPostButton(),
        ],
      ),
    );
  }

  Widget _buildPostTypeInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightGrey.value.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: grey2.value.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: primaryColor.value, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Post type: ${_getPostTypeName(controller.selectedPostType.value)}',
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
            ),
          ),
        ],
      ),
    );
  }

  String _getPostTypeName(PostType type) {
    switch (type) {
      case PostType.text:
        return 'Text';
      case PostType.image:
        return 'Image';
      case PostType.video:
        return 'Video';
      case PostType.poll:
        return 'Poll';
    }
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          controller.selectedPostType.value == PostType.poll ? 'Description (Optional)' : 'Content',
          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: contentController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: controller.selectedPostType.value == PostType.poll ? 'Add a description...' : 'What\'s on your mind?',
            hintStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightGrey.value),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightGrey.value),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor.value),
            ),
            filled: true,
            fillColor: cardColor.value,
          ),
        ),
      ],
    );
  }

  Widget _buildPollSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question',
          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: questionController,
          decoration: InputDecoration(
            hintText: 'Ask a question...',
            hintStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightGrey.value),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: lightGrey.value),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor.value),
            ),
            filled: true,
            fillColor: cardColor.value,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Poll Options',
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
            ),
            if (pollOptionControllers.length < 5)
              TextButton(
                onPressed: _addPollOption,
                child: Text(
                  '+ Add Option',
                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...pollOptionControllers.asMap().entries.map((entry) {
          final index = entry.key;
          return _buildPollOptionField(index);
        }),
      ],
    );
  }

  Widget _buildPollOptionField(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: pollOptionControllers[index],
              decoration: InputDecoration(
                hintText: 'Option ${index + 1}',
                hintStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: lightGrey.value),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: lightGrey.value),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryColor.value),
                ),
                filled: true,
                fillColor: cardColor.value,
              ),
            ),
          ),
          if (pollOptionControllers.length > 2)
            IconButton(
              onPressed: () => _removePollOption(index),
              icon: Icon(Icons.remove_circle_outline, color: errorTxtColor.value),
            ),
        ],
      ),
    );
  }

  void _addPollOption() {
    if (pollOptionControllers.length < 5) {
      setState(() {
        pollOptionControllers.add(TextEditingController());
      });
    }
  }

  void _removePollOption(int index) {
    if (pollOptionControllers.length > 2) {
      setState(() {
        pollOptionControllers[index].dispose();
        pollOptionControllers.removeAt(index);
      });
    }
  }

  Widget _buildMediaSection() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Media',
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
          ),
          const SizedBox(height: 12),
          if (controller.selectedMediaUrls.isEmpty && controller.selectedMediaFiles.isEmpty) _buildMediaPicker() else _buildSelectedMedia(),
        ],
      ),
    );
  }

  Widget _buildMediaPicker() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        color: lightGrey.value,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: grey2.value.withOpacity(0.3), style: BorderStyle.solid),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _pickMedia,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_outlined, color: grey2.value, size: 40),
              const SizedBox(height: 8),
              Text(
                controller.selectedPostType.value == PostType.image ? 'Add Image' : 'Add Video',
                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedMedia() {
    return Column(
      children: [
        if (controller.selectedMediaFiles.isNotEmpty) ...controller.selectedMediaFiles.map((file) => _buildMediaPreview(file.path, isFile: true)),
        if (controller.selectedMediaUrls.isNotEmpty) ...controller.selectedMediaUrls.map((url) => _buildMediaPreview(url, isFile: false)),
      ],
    );
  }

  Widget _buildMediaPreview(String pathOrUrl, {required bool isFile}) {
    final isVideo =
        pathOrUrl.toLowerCase().contains('.mp4') ||
        pathOrUrl.toLowerCase().contains('.mov') ||
        pathOrUrl.toLowerCase().contains('.avi') ||
        pathOrUrl.toLowerCase().contains('video');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 200,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: darkGrey.value),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: isFile
                ? (isVideo
                      ? FutureBuilder<Uint8List?>(
                          future: _getVideoThumbnail(pathOrUrl),
                          builder: (context, snapshot) {
                            if (snapshot.hasData && snapshot.data != null) {
                              return Image.memory(snapshot.data!, fit: BoxFit.cover, width: double.infinity, height: 200);
                            }
                            return Container(
                              color: darkGrey.value,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                        )
                      : Image.file(File(pathOrUrl), fit: BoxFit.cover, width: double.infinity, height: 200))
                : (isVideo
                      ? FutureBuilder<Uint8List?>(
                          future: _getVideoThumbnail(pathOrUrl),
                          builder: (context, snapshot) {
                            if (snapshot.hasData && snapshot.data != null) {
                              return Image.memory(snapshot.data!, fit: BoxFit.cover, width: double.infinity, height: 200);
                            }
                            return Container(
                              color: darkGrey.value,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                        )
                      : Image.network(
                          pathOrUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 200,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: darkGrey.value,
                              child: Icon(Icons.error, color: errorTxtColor.value),
                            );
                          },
                        )),
          ),
          if (isVideo)
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                child: Icon(Icons.play_arrow, color: Colors.white, size: 40),
              ),
            ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              onPressed: () {
                if (isFile) {
                  controller.selectedMediaFiles.removeWhere((file) => file.path == pathOrUrl);
                } else {
                  controller.selectedMediaUrls.remove(pathOrUrl);
                }
                setState(() {
                  _hasNewMedia = true;
                });
              },
              icon: Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: Colors.black.withOpacity(0.6), padding: const EdgeInsets.all(8)),
            ),
          ),
        ],
      ),
    );
  }

  Future<Uint8List?> _getVideoThumbnail(String videoPath) async {
    if (_videoThumbnails.containsKey(videoPath)) {
      return _videoThumbnails[videoPath];
    }

    try {
      final thumbnail = await VideoThumbnail.thumbnailData(video: videoPath, imageFormat: ImageFormat.JPEG, maxWidth: 400, quality: 85, timeMs: 1000);

      if (thumbnail != null) {
        _videoThumbnails[videoPath] = thumbnail;
      }

      return thumbnail;
    } catch (e) {
      print('⚠️ Error generating thumbnail: $e');
      return null;
    }
  }

  Future<void> _pickMedia() async {
    final postType = controller.selectedPostType.value;
    final isImage = postType == PostType.image;

    final imagePicker = ImagePickerActionSheet(
      onCompletion: (result) async {
        if (result == null || result == 'No file selected.') {
          return;
        }

        if (result is XFile) {
          controller.setSelectedMediaFile(File(result.path));
          setState(() {
            _hasNewMedia = true;
          });
        } else if (result is File) {
          controller.setSelectedMediaFile(result);
          setState(() {
            _hasNewMedia = true;
          });
        }
      },
    );

    // For video posts, use ImagePicker directly
    if (!isImage) {
      final XFile? file = await _imagePicker.pickVideo(source: ImageSource.gallery);
      if (file != null) {
        controller.setSelectedMediaFile(File(file.path));
        setState(() {
          _hasNewMedia = true;
        });
      }
    } else {
      // For image posts, use ImagePickerActionSheet
      imagePicker.showImagePickerActionSheet(context);
    }
  }

  Widget _buildBottomPostButton() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor.value,
          boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.isCreatingPost.value ? null : _handleUpdatePost,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor.value,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                disabledBackgroundColor: grey2.value,
              ),
              child: controller.isCreatingPost.value
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(btnTxtColor.value))),
                        const SizedBox(width: 12),
                        Text(
                          'Updating...',
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
                        ),
                      ],
                    )
                  : Text(
                      'Update Post',
                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleUpdatePost() async {
    final postType = controller.selectedPostType.value;

    // Validate based on post type
    if (postType == PostType.text && contentController.text.trim().isEmpty) {
      controllerToast('Error', 'Please enter some content', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      return;
    }

    if ((postType == PostType.image || postType == PostType.video) && controller.selectedMediaUrls.isEmpty && controller.selectedMediaFiles.isEmpty) {
      controllerToast('Error', 'Please select media', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
      return;
    }

    if (postType == PostType.poll) {
      if (questionController.text.trim().isEmpty) {
        controllerToast('Error', 'Please enter a question', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return;
      }

      final validOptions = pollOptionControllers.where((controller) => controller.text.trim().isNotEmpty).toList();
      if (validOptions.length < 2) {
        controllerToast('Error', 'Please add at least 2 poll options', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
        return;
      }
    }

    // Prepare data
    final content = contentController.text.trim();
    List<String>? mediaUrls;
    if (!_hasNewMedia && controller.selectedMediaUrls.isNotEmpty) {
      // Use existing media URLs if no new media was selected
      mediaUrls = controller.selectedMediaUrls.toList();
    }

    String? question;
    List<String>? pollOptions;
    if (postType == PostType.poll) {
      question = questionController.text.trim();
      pollOptions = pollOptionControllers.where((controller) => controller.text.trim().isNotEmpty).map((controller) => controller.text.trim()).toList();
    }

    // Call update
    final success = await controller.updatePost(
      postId: widget.post.id!,
      content: content,
      type: postType,
      mediaUrls: mediaUrls,
      question: question,
      pollOptionsList: pollOptions,
      context: context,
    );
    if (success == true) {
      Get.back();
    }

    // Navigation is handled in the controller after successful update
    // No need to call Get.back() here as it's already done in the controller
  }
}
