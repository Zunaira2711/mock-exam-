import '../entities/post.dart';

/// Thrown when someone tries to claim a post that is already claimed
/// (including when another student won the race a moment earlier).
class AlreadyClaimedException implements Exception {
  const AlreadyClaimedException();
  @override
  String toString() => 'This item has already been claimed.';
}

class CannotClaimOwnPostException implements Exception {
  const CannotClaimOwnPostException();
  @override
  String toString() => 'You cannot claim your own post.';
}

class PostNotFoundException implements Exception {
  const PostNotFoundException();
  @override
  String toString() => 'This post no longer exists.';
}

/// Generic backend failure with a user-readable message.
class PostFailure implements Exception {
  const PostFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

abstract class PostRepository {
  /// Live stream of all posts, newest first.
  Stream<List<Post>> watchPosts();

  Future<void> createPost(NewPost post);

  /// Atomically marks the post as claimed by [userId].
  /// Must throw [AlreadyClaimedException] if it was claimed already.
  Future<void> claimPost({required String postId, required String userId});
}
