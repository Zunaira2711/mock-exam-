import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found/core/theme/app_theme.dart';
import 'package:lost_found/features/posts/domain/entities/post.dart';
import 'package:lost_found/features/posts/domain/repositories/post_repository.dart';
import 'package:lost_found/features/posts/domain/usecases/post_usecases.dart';
import 'package:lost_found/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:lost_found/features/posts/presentation/pages/posts_page.dart';

import '../../../helpers/fixtures.dart';

/// In-memory repository so the screen renders with no Firebase.
class FakePostRepository implements PostRepository {
  FakePostRepository(this.posts);
  final List<Post> posts;

  @override
  Stream<List<Post>> watchPosts() => Stream.value(posts);

  @override
  Future<void> createPost(NewPost post) async {}

  @override
  Future<void> claimPost({required String postId, required String userId}) async {}
}

void main() {
  testWidgets('posts list — loaded state with seeded posts', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // phone portrait
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final repo = FakePostRepository(seedPosts);
    final cubit = PostsCubit(
      watchPosts: WatchPosts(repo),
      claimPost: ClaimPost(repo),
      currentUserId: 'me',
    )..start();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: BlocProvider.value(
          value: cubit,
          child: PostsPage(onSignOut: () {}, onNewPost: () {}),
        ),
      ),
    );

    // Let the stream deliver, then show open + claimed so both styles appear.
    await tester.pump();
    cubit.setStatusFilter(StatusFilter.all);
    await tester.pumpAndSettle();

    expect(cubit.state.status, PostsStatus.loaded);
    expect(find.text('CLAIMED'), findsOneWidget);

    await expectLater(
      find.byType(PostsPage),
      matchesGoldenFile('goldens/posts_page_loaded.png'),
    );
  });
}
