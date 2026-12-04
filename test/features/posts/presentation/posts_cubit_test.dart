import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found/features/posts/domain/entities/post.dart';
import 'package:lost_found/features/posts/domain/repositories/post_repository.dart';
import 'package:lost_found/features/posts/domain/usecases/post_usecases.dart';
import 'package:lost_found/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository repo;

  PostsCubit build() => PostsCubit(
        watchPosts: WatchPosts(repo),
        claimPost: ClaimPost(repo),
        currentUserId: 'me',
      );

  setUp(() => repo = MockPostRepository());

  group('loading posts', () {
    blocTest<PostsCubit, PostsState>(
      'loading -> loaded, and claimed posts are hidden by default',
      setUp: () => when(() => repo.watchPosts())
          .thenAnswer((_) => Stream.value(seedPosts)),
      build: build,
      act: (c) => c.start(),
      verify: (c) {
        expect(c.state.status, PostsStatus.loaded);
        expect(c.state.visiblePosts.any((p) => p.isClaimed), isFalse);
        expect(c.state.visiblePosts.length, 3);
      },
    );

    blocTest<PostsCubit, PostsState>(
      'emits empty when there are no posts',
      setUp: () => when(() => repo.watchPosts())
          .thenAnswer((_) => Stream.value(const <Post>[])),
      build: build,
      act: (c) => c.start(),
      verify: (c) => expect(c.state.status, PostsStatus.empty),
    );

    blocTest<PostsCubit, PostsState>(
      'emits error when the stream fails',
      setUp: () => when(() => repo.watchPosts())
          .thenAnswer((_) => Stream.error(const PostFailure('offline'))),
      build: build,
      act: (c) => c.start(),
      verify: (c) {
        expect(c.state.status, PostsStatus.error);
        expect(c.state.errorMessage, 'offline');
      },
    );

    blocTest<PostsCubit, PostsState>(
      'filters by category and status',
      setUp: () => when(() => repo.watchPosts())
          .thenAnswer((_) => Stream.value(seedPosts)),
      build: build,
      act: (c) async {
        c.start();
        await Future<void>.delayed(Duration.zero);
        c.setStatusFilter(StatusFilter.claimed);
        c.setCategory(PostCategory.charger);
      },
      verify: (c) {
        expect(c.state.visiblePosts.map((p) => p.id), ['3']);
      },
    );
  });

  group('claim', () {
    blocTest<PostsCubit, PostsState>(
      'success shows a confirmation message',
      setUp: () => when(() => repo.claimPost(
              postId: any(named: 'postId'), userId: any(named: 'userId')))
          .thenAnswer((_) async {}),
      build: build,
      act: (c) => c.claim(makePost(id: 'p1', title: 'Umbrella')),
      expect: () => [
        isA<PostsState>().having((s) => s.claimingId, 'claimingId', 'p1'),
        isA<PostsState>()
            .having((s) => s.claimingId, 'claimingId', isNull)
            .having((s) => s.message, 'message', contains('You claimed')),
      ],
      verify: (_) =>
          verify(() => repo.claimPost(postId: 'p1', userId: 'me')).called(1),
    );

    blocTest<PostsCubit, PostsState>(
      'already-claimed post is rejected and the repository is never called',
      build: build,
      act: (c) => c.claim(makePost(status: PostStatus.claimed)),
      expect: () => [
        isA<PostsState>().having((s) => s.claimingId, 'claimingId', 'p1'),
        isA<PostsState>()
            .having((s) => s.message, 'message', contains('already claimed')),
      ],
      verify: (_) => verifyNever(() => repo.claimPost(
          postId: any(named: 'postId'), userId: any(named: 'userId'))),
    );

    blocTest<PostsCubit, PostsState>(
      'losing the race (transaction says already claimed) is rejected',
      setUp: () => when(() => repo.claimPost(
              postId: any(named: 'postId'), userId: any(named: 'userId')))
          .thenThrow(const AlreadyClaimedException()),
      build: build,
      act: (c) => c.claim(makePost()),
      verify: (c) {
        expect(c.state.claimingId, isNull);
        expect(c.state.message, contains('already claimed'));
      },
    );
  });
}
