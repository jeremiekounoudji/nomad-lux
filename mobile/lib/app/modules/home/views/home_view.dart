import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../widgets/state_views.dart';
import '../controllers/home_controller.dart';
import '../widgets/feed_post.dart';
import '../widgets/stories_row.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Wordmark(size: 30),
        actions: [
          IconButton(onPressed: controller.openActivity, icon: const FaIcon(FontAwesomeIcons.heart, size: AppSizes.icon)),
          IconButton(onPressed: controller.openSaved, icon: const FaIcon(FontAwesomeIcons.bookmark, size: AppSizes.icon)),
          const SizedBox(width: AppSpace.s1),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.textSecondary,
        onRefresh: controller.refreshFeed,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels > n.metrics.maxScrollExtent - 800) controller.loadMore();
            return false;
          },
          child: Obx(() {
            final posts = controller.posts;
            final loading = controller.loading.value;
            final error = controller.error.value;
            return CustomScrollView(
              controller: controller.scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: StoriesRow()),
                const SliverToBoxAdapter(child: Divider()),
                if (loading && posts.isEmpty)
                  SliverList.builder(itemCount: 2, itemBuilder: (_, _) => const FeedPostShimmer())
                else if (error != null && posts.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: ErrorState(message: error, onRetry: controller.refreshFeed))
                else if (posts.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(icon: FontAwesomeIcons.house, title: 'No stays yet', subtitle: 'New listings will appear here.'),
                  )
                else
                  SliverList.builder(
                    itemCount: posts.length + 1,
                    itemBuilder: (_, i) => i < posts.length
                        ? FeedPost(key: ValueKey(posts[i].id), property: posts[i])
                        : Obx(() => controller.loadingMore.value ? const FeedPostShimmer() : const SizedBox(height: AppSpace.s8)),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
