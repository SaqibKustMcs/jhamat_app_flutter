import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'community_controller.dart';
import 'widgets/post_item.dart';

class SavedPostsScreen extends StatelessWidget {
  const SavedPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CommunityController controller = Get.find<CommunityController>();

    // Load saved posts when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.currentSavedPage.value = 1;
      controller.loadSavedPosts(refresh: true);
    });

    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back, color: darkGrey.value),
        ),
        title: Text(
          'Saved Posts',
          style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
        ),
        centerTitle: true,
      ),
      body: Obx(
        () => controller.isLoadingSavedPosts.value && controller.savedPosts.isEmpty
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value),
                ),
              )
            : controller.savedPosts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bookmark_border, size: 64, color: grey2.value),
                        SizedBox(height: 16),
                        Text(
                          'No saved posts yet',
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", color: grey2.value, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Save posts you want to view later',
                          style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: grey2.value),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      controller.currentSavedPage.value = 1;
                      await controller.loadSavedPosts(refresh: true);
                    },
                    color: primaryColor.value,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification scrollInfo) {
                        if (!controller.isLoadingMoreSavedPosts.value &&
                            controller.hasMoreSavedPosts.value &&
                            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
                          controller.loadSavedPosts();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: controller.savedPosts.length + (controller.isLoadingMoreSavedPosts.value ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == controller.savedPosts.length) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value),
                                ),
                              ),
                            );
                          }

                          final post = controller.savedPosts[index];
                          return PostItem(
                            post: post,
                            onLike: () => controller.toggleLike(post.id!),
                            onComment: () {
                              // Handle comment
                            },
                            onShare: () => controller.sharePost(post),
                          );
                        },
                      ),
                    ),
                  ),
      ),
    );
  }
}
