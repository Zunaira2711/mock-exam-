import '../entities/post.dart';
import '../repositories/post_repository.dart';

class WatchPosts {
  const WatchPosts(this._repository);
  final PostRepository _repository;

  Stream<List<Post>> call() => _repository.watchPosts();
}

class CreatePost {
  const CreatePost(this._repository);
  final PostRepository _repository;

  Future<void> call(NewPost post) {
    if (post.title.trim().isEmpty) {
      throw const PostFailure('Title is required.');
    }
    if (post.location.trim().isEmpty) {
      throw const PostFailure('Location is required.');
    }
    return _repository.createPost(post);
  }
}

/// Claim rules:
///  * a post that is already claimed is rejected immediately;
///  * you can't claim your own post;
///  * otherwise the repository performs the atomic (transactional) claim,
///    which can still throw [AlreadyClaimedException] if someone else
///    claimed it a moment earlier.
class ClaimPost {
  const ClaimPost(this._repository);
  final PostRepository _repository;

  Future<void> call({required Post post, required String userId}) async {
    if (post.isClaimed) throw const AlreadyClaimedException();
    if (post.authorId == userId) throw const CannotClaimOwnPostException();
    await _repository.claimPost(postId: post.id, userId: userId);
  }
}
