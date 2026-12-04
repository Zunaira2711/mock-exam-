import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found/features/posts/domain/entities/post.dart';
import 'package:lost_found/features/posts/domain/repositories/post_repository.dart';
import 'package:lost_found/features/posts/domain/usecases/post_usecases.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository repo;
  late ClaimPost claimPost;

  setUp(() {
    repo = MockPostRepository();
    claimPost = ClaimPost(repo);
  });

  test('claims an open post through the repository', () async {
    when(() => repo.claimPost(postId: any(named: 'postId'), userId: any(named: 'userId')))
        .thenAnswer((_) async {});

    await claimPost(post: makePost(id: 'p1'), userId: 'me');

    verify(() => repo.claimPost(postId: 'p1', userId: 'me')).called(1);
  });

  test('rejects a post that is already claimed, without hitting the repository',
      () async {
    final claimed = makePost(status: PostStatus.claimed);

    await expectLater(
      claimPost(post: claimed, userId: 'me'),
      throwsA(isA<AlreadyClaimedException>()),
    );
    verifyNever(() => repo.claimPost(
        postId: any(named: 'postId'), userId: any(named: 'userId')));
  });

  test('rejects when another student claimed it first (transaction lost the race)',
      () async {
    when(() => repo.claimPost(postId: any(named: 'postId'), userId: any(named: 'userId')))
        .thenThrow(const AlreadyClaimedException());

    await expectLater(
      claimPost(post: makePost(), userId: 'me'),
      throwsA(isA<AlreadyClaimedException>()),
    );
  });

  test('rejects claiming your own post', () async {
    await expectLater(
      claimPost(post: makePost(authorId: 'me'), userId: 'me'),
      throwsA(isA<CannotClaimOwnPostException>()),
    );
    verifyNever(() => repo.claimPost(
        postId: any(named: 'postId'), userId: any(named: 'userId')));
  });
}
