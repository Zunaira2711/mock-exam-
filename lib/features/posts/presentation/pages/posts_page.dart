import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/posts_cubit.dart';
import '../widgets/filter_bar.dart';
import '../widgets/post_card.dart';

/// Pure UI: expects a [PostsCubit] above it. The sign-out and "new post"
/// actions are passed in so this screen can be golden-tested without Firebase.
class PostsPage extends StatelessWidget {
  const PostsPage({super.key, this.onSignOut, this.onNewPost});

  final VoidCallback? onSignOut;
  final VoidCallback? onNewPost;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost & Found'),
        actions: [
          if (onSignOut != null)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: onSignOut,
            ),
        ],
      ),
      floatingActionButton: onNewPost == null
          ? null
          : FloatingActionButton.extended(
              onPressed: onNewPost,
              icon: const Icon(Icons.add),
              label: const Text('Post item'),
            ),
      body: BlocListener<PostsCubit, PostsState>(
        listenWhen: (a, b) => b.message != null && a.message != b.message,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
          context.read<PostsCubit>().clearMessage();
        },
        child: const Column(
          children: [
            FilterBar(),
            Expanded(child: _PostsBody()),
          ],
        ),
      ),
    );
  }
}

class _PostsBody extends StatelessWidget {
  const _PostsBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsCubit, PostsState>(
      builder: (context, state) {
        final cubit = context.read<PostsCubit>();
        switch (state.status) {
          case PostsStatus.loading:
            return const LoadingView();
          case PostsStatus.error:
            return MessageView(
              icon: Icons.cloud_off,
              title: 'Couldn\'t load posts',
              subtitle: state.errorMessage,
              actionLabel: 'Retry',
              onAction: cubit.start,
            );
          case PostsStatus.empty:
            return const MessageView(
              icon: Icons.inventory_2_outlined,
              title: 'Nothing here yet',
              subtitle: 'No posts match these filters.',
            );
          case PostsStatus.loaded:
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(Gap.md, Gap.sm, Gap.md, 96),
              itemCount: state.visiblePosts.length,
              separatorBuilder: (_, __) => const SizedBox(height: Gap.md),
              itemBuilder: (context, i) {
                final post = state.visiblePosts[i];
                return PostCard(
                  post: post,
                  isMine: post.authorId == cubit.currentUserId,
                  isClaiming: state.claimingId == post.id,
                  onClaim: () => cubit.claim(post),
                );
              },
            );
        }
      },
    );
  }
}
