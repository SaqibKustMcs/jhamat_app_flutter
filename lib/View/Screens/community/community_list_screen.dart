import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Constants/colors.dart';
import 'community_controller.dart';
import 'models/post_model.dart';
import 'widgets/post_item.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';

class CommunityListScreen extends StatefulWidget {
  const CommunityListScreen({super.key});

  @override
  State<CommunityListScreen> createState() => _CommunityListScreenState();
}

class _CommunityListScreenState extends State<CommunityListScreen> {
  late final CommunityController controller;
  
  @override
  void initState() {
    super.initState();
    // Get or create controller instance
    if (Get.isRegistered<CommunityController>()) {
      controller = Get.find<CommunityController>();
    } else {
      controller = Get.put(CommunityController());
    }
    // Load posts when screen initializes if not already loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.posts.isEmpty && !controller.isLoading.value) {
        print('🔄 CommunityListScreen: Loading posts on init...');
        controller.loadPosts(refresh: true);
      } else {
        print('ℹ️ CommunityListScreen: Posts already loaded or loading in progress');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0,
        title: Text(
          'Community',
          style: TextStyle(fontSize: 24, fontFamily: "Nunito Sans", fontWeight: FontWeight.bold, color: darkGrey.value),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const CreatePostScreen()),
            icon: Icon(Icons.add, color: primaryColor.value),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshPosts,
        color: primaryColor.value,
        child: Obx(() {
          if (controller.isLoading.value && controller.posts.isEmpty) {
            return _buildLoadingState();
          }

          if (controller.posts.isEmpty) {
            return _buildEmptyState();
          }

          return _buildPostsList(controller);
        }),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => Get.to(() => const CreatePostScreen()),
      //   backgroundColor: primaryColor.value,
      //   child: const Icon(Icons.add, color: Colors.white),
      // ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: primaryColor.value),
          const SizedBox(height: 16),
          Text(
            'Loading posts...',
            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", color: grey2.value),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: grey2.value.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No posts yet',
            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to share something\nwith the community!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Get.to(() => const CreatePostScreen()),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor.value,
              foregroundColor: btnTxtColor.value,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: Text(
              'Create First Post',
              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList(CommunityController controller) {
    return ListView.builder(
      // padding: const EdgeInsets.all(16),
      itemCount: controller.posts.length + (controller.isLoadingMore.value ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < controller.posts.length) {
          final post = controller.posts[index];
          return PostItem(
            post: post,
            onTap: () => Get.to(() => PostDetailScreen(post: post)),
            onLike: () => controller.toggleLike(post.id!),
            onShare: () => controller.sharePost(post),
          );
        } else {
          // Loading indicator for pagination
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CircularProgressIndicator(color: primaryColor.value),
            ),
          );
        }
      },
      controller: _createScrollController(controller),
    );
  }

  ScrollController _createScrollController(CommunityController controller) {
    final scrollController = ScrollController();
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
        controller.loadMorePosts();
      }
    });
    return scrollController;
  }
}
