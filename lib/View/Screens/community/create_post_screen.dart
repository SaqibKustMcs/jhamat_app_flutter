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

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final CommunityController controller = Get.find<CommunityController>();
  final TextEditingController contentController = TextEditingController();
  final TextEditingController questionController = TextEditingController();
  final List<TextEditingController> pollOptionControllers = [];
  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, Uint8List?> _videoThumbnails = {}; // Cache for video thumbnails

  @override
  void initState() {
    super.initState();
    _initializePollOptions();
  }

  void _initializePollOptions() {
    // Initialize with 2 poll options
    for (int i = 0; i < 2; i++) {
      pollOptionControllers.add(TextEditingController());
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
          'Create Post',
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
                    _buildPostTypeSelector(),
                    const SizedBox(height: 20),
                    _buildContentSection(),
                    const SizedBox(height: 20),
                    if (controller.selectedPostType.value == PostType.poll) _buildPollSection(),
                    if (controller.selectedPostType.value == PostType.image || controller.selectedPostType.value == PostType.video) _buildMediaSection(),
                    const SizedBox(height: 80), // Extra padding for bottom button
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

  Widget _buildPostTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: PostType.values.map((type) {
          final isSelected = controller.selectedPostType.value == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.setPostType(type),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? cardColor.value : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected ? [BoxShadow(color: darkGrey.value.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))] : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_getPostTypeIcon(type), size: 18, color: isSelected ? primaryColor.value : grey2.value),
                    const SizedBox(width: 8),
                    Text(
                      _getPostTypeLabel(type),
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: isSelected ? primaryColor.value : grey2.value),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          controller.selectedPostType.value == PostType.poll ? 'Question' : 'What\'s on your mind?',
          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller.selectedPostType.value == PostType.poll ? questionController : contentController,
          maxLines: controller.selectedPostType.value == PostType.text ? 6 : 3,
          decoration: InputDecoration(
            hintText: controller.selectedPostType.value == PostType.poll ? 'Ask your question...' : 'Share your thoughts...',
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
        // if (controller.selectedPostType.value != PostType.poll) ...[
        //   const SizedBox(height: 12),
        //   Text(
        //     'Add details about your post...',
        //     style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: darkGrey.value),
        //   ),
        //   const SizedBox(height: 8),
        //   TextField(
        //     controller: contentController,
        //     maxLines: 4,
        //     decoration: InputDecoration(
        //       hintText: 'Tell us more about it...',
        //       hintStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
        //       border: OutlineInputBorder(
        //         borderRadius: BorderRadius.circular(12),
        //         borderSide: BorderSide(color: lightGrey.value),
        //       ),
        //       enabledBorder: OutlineInputBorder(
        //         borderRadius: BorderRadius.circular(12),
        //         borderSide: BorderSide(color: lightGrey.value),
        //       ),
        //       focusedBorder: OutlineInputBorder(
        //         borderRadius: BorderRadius.circular(12),
        //         borderSide: BorderSide(color: primaryColor.value),
        //       ),
        //       filled: true,
        //       fillColor: cardColor.value,
        //     ),
        //   ),
        // ],
      ],
    );
  }

  Widget _buildPollSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
    if (index >= pollOptionControllers.length) {
      pollOptionControllers.add(TextEditingController());
    }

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
              Icon(controller.selectedPostType.value == PostType.image ? Icons.image_outlined : Icons.videocam_outlined, size: 40, color: grey2.value),
              const SizedBox(height: 8),
              Text(
                controller.selectedPostType.value == PostType.image ? 'Add Images' : 'Add Video',
                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedMedia() {
    return Obx(() {
      // Prioritize showing selectedMediaFiles if available, otherwise show selectedMediaUrls
      final hasFiles = controller.selectedMediaFiles.isNotEmpty;
      final itemCount = hasFiles ? controller.selectedMediaFiles.length : controller.selectedMediaUrls.length;

      return Container(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: itemCount,
          itemBuilder: (context, index) {
            return Container(
              width: 120,
              margin: EdgeInsets.only(right: index < itemCount - 1 ? 12 : 0),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: hasFiles ? _buildMediaFromFile(controller.selectedMediaFiles[index]) : _buildMediaFromUrl(controller.selectedMediaUrls[index]),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        if (hasFiles) {
                          final removedFile = controller.selectedMediaFiles[index];
                          // Remove thumbnail from cache if it's a video
                          if (controller.selectedPostType.value == PostType.video) {
                            _videoThumbnails.remove(removedFile.path);
                          }
                          controller.selectedMediaFiles.removeAt(index);
                        } else {
                          controller.selectedMediaUrls.removeAt(index);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: darkGrey.value.withOpacity(0.8), shape: BoxShape.circle),
                        child: Icon(Icons.close, color: btnTxtColor.value, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildMediaFromFile(File file) {
    if (controller.selectedPostType.value == PostType.image) {
      return Image.file(
        file,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: lightGrey.value,
            child: Icon(Icons.image_not_supported, color: grey2.value),
          );
        },
      );
    } else {
      // Video with thumbnail
      final thumbnail = _videoThumbnails[file.path];
      return Stack(
        fit: StackFit.expand,
        children: [
          if (thumbnail != null)
            Image.memory(
              thumbnail,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildVideoPlaceholder();
              },
            )
          else
            _buildVideoPlaceholder(),
          // Play icon overlay
          Center(
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.play_circle_filled, color: Colors.white, size: 32),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildVideoPlaceholder() {
    return Container(
      color: darkGrey.value.withOpacity(0.9),
      child: Icon(Icons.videocam, color: btnTxtColor.value, size: 40),
    );
  }

  Widget _buildMediaFromUrl(String url) {
    return controller.selectedPostType.value == PostType.image
        ? Image.network(
            url,
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: lightGrey.value,
                child: Icon(Icons.image_not_supported, color: grey2.value),
              );
            },
          )
        : Container(
            color: darkGrey.value.withOpacity(0.9),
            child: Icon(Icons.play_circle_outline, color: btnTxtColor.value, size: 40),
          );
  }

  IconData _getPostTypeIcon(PostType type) {
    switch (type) {
      case PostType.text:
        return Icons.text_fields;
      case PostType.image:
        return Icons.image;
      case PostType.video:
        return Icons.videocam;
      case PostType.poll:
        return Icons.poll;
    }
  }

  String _getPostTypeLabel(PostType type) {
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

  Future<void> _pickMedia() async {
    if (controller.selectedPostType.value == PostType.image) {
      _pickImage();
    } else if (controller.selectedPostType.value == PostType.video) {
      _pickVideo();
    }
  }

  Future<void> _pickImage() async {
    final imagePicker = ImagePickerActionSheet(
      onCompletion: (file) async {
        File? selectedFile;

        // Handle different return types from ImagePickerActionSheet (following createShop.dart pattern)
        if (file != null) {
          if (file is File) {
            selectedFile = file;
          } else if (file is XFile) {
            selectedFile = File(file.path);
          } else if (file is String && file == 'No file selected.') {
            print('ℹ️ No image selected');
            return;
          } else {
            print('❌ Invalid file type: ${file.runtimeType}');
            controllerToast('Error', 'Invalid file type selected', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
            return;
          }

          if (selectedFile != null) {
            print('✅ Image selected: ${selectedFile.path}');
            // Store the file locally (no immediate upload, like createShop.dart)
            controller.setSelectedMediaFile(selectedFile);
          }
        } else {
          print('ℹ️ No file selected');
        }
      },
    );

    imagePicker.showImagePickerActionSheet(context);
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        print('✅ Video selected: ${video.path}');
        // Store the file locally (no immediate upload, like createShop.dart)
        final videoFile = File(video.path);
        controller.setSelectedMediaFile(videoFile);
        
        // Generate thumbnail for the video
        _generateVideoThumbnail(videoFile);
      }
    } catch (e) {
      print('❌ Error picking video: $e');
      controllerToast('Error', 'Failed to pick video. Please try again.', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
    }
  }

  Future<void> _generateVideoThumbnail(File videoFile) async {
    try {
      print('📸 Generating thumbnail for video: ${videoFile.path}');
      final thumbnail = await VideoThumbnail.thumbnailData(
        video: videoFile.path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        quality: 75,
      );

      if (thumbnail != null) {
        setState(() {
          _videoThumbnails[videoFile.path] = thumbnail;
        });
        print('✅ Thumbnail generated successfully');
      } else {
        print('⚠️ Failed to generate thumbnail');
      }
    } catch (e) {
      print('❌ Error generating video thumbnail: $e');
      // Don't show error to user, just use placeholder
    }
  }

  Widget _buildBottomPostButton() {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor.value,
          boxShadow: [BoxShadow(color: darkGrey.value.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: controller.isCreatingPost.value ? null : _createPost,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor.value,
              disabledBackgroundColor: grey2.value.withOpacity(0.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: controller.isCreatingPost.value
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(btnTxtColor.value))),
                      const SizedBox(width: 12),
                      Text(
                        'Posting...',
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
                      ),
                    ],
                  )
                : Text(
                    'Post',
                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: btnTxtColor.value),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _createPost() async {
    try {
      String content = contentController.text.trim();

      if (controller.selectedPostType.value == PostType.poll) {
        final question = questionController.text.trim();
        final pollOptions = pollOptionControllers.map((controller) => controller.text.trim()).where((text) => text.isNotEmpty).toList();

        if (question.isEmpty) {
          controllerToast('Error', 'Please enter a question');
          return;
        }

        if (pollOptions.length < 2) {
          controllerToast('Error', 'Please add at least 2 poll options');
          return;
        }

        print('📝 Creating poll post...');
        final success = await controller.createPost(
          content: content,
          type: PostType.poll,
          question: question,
          pollOptionsList: pollOptions,
          context: context, // Pass context for uploads
        );

        print('📝 Poll post creation result: $success');

        if (success) {
          // Clear form data
          _clearFormData();

          // Navigate back first (before refresh to avoid any blocking)
          print('🔙 Navigating back...');
          Get.back();

          // Then refresh posts in background
          Future.delayed(Duration(milliseconds: 100), () {
            controller
                .refreshPosts()
                .then((_) {
                  print('✅ Posts refreshed successfully');
                })
                .catchError((e) {
                  print('⚠️ Error refreshing posts: $e');
                });
          });

          print('✅ Navigation initiated');
        } else {
          print('❌ Post creation failed');
        }
      } else {
        // Updated validation to check both selectedMediaUrls and selectedMediaFiles
        if (content.isEmpty && controller.selectedMediaUrls.isEmpty && controller.selectedMediaFiles.isEmpty) {
          controllerToast('Error', 'Please add some content or media');
          return;
        }

        print('📝 Creating post...');
        final success = await controller.createPost(
          content: content,
          type: controller.selectedPostType.value,
          mediaUrls: controller.selectedMediaUrls.isNotEmpty ? controller.selectedMediaUrls.toList() : null, // Keep for backward compatibility
          context: context, // Pass context for uploads
        );

        print('📝 Post creation result: $success');

        if (success) {
          // Clear form data
          _clearFormData();

          // Navigate back first (before refresh to avoid any blocking)
          print('🔙 Navigating back...');
          Get.back();

          // Then refresh posts in background
          Future.delayed(Duration(milliseconds: 100), () {
            controller
                .refreshPosts()
                .then((_) {
                  print('✅ Posts refreshed successfully');
                })
                .catchError((e) {
                  print('⚠️ Error refreshing posts: $e');
                });
          });

          print('✅ Navigation initiated');
        } else {
          print('❌ Post creation failed');
        }
      }
    } catch (e) {
      print('❌ Error in _createPost: $e');
      controllerToast('Error', 'Failed to create post', snackPosition: SnackPosition.BOTTOM, backgroundColor: errorTxtColor.value, colorText: btnTxtColor.value);
    }
  }

  void _clearFormData() {
    // Clear text controllers
    contentController.clear();
    questionController.clear();

    // Clear poll options
    for (var controller in pollOptionControllers) {
      controller.clear();
    }

    // Clear controller state (already done in controller._resetPostForm, but ensure it's cleared)
    print('✅ Form data cleared');
  }
}
