import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../models/post_model.dart';

class FirestorePostRepository implements PostRepository {
  FirestorePostRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  @override
  Stream<List<Post>> watchPosts() {
    return _posts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PostModel.fromDoc).toList())
        .handleError((Object e) {
      throw PostFailure(_message(e));
    });
  }

  @override
  Future<void> createPost(NewPost post) async {
    try {
      await _posts.add(PostModel.toCreateMap(post));
    } on FirebaseException catch (e) {
      throw PostFailure(_message(e));
    }
  }

  /// Transaction: read the post, verify it is still open, then mark it
  /// claimed. If two students tap "Claim" together, Firestore retries the
  /// loser's transaction, which then sees status == 'claimed' and fails.
  @override
  Future<void> claimPost({
    required String postId,
    required String userId,
  }) async {
    final ref = _posts.doc(postId);
    try {
      await _firestore.runTransaction<void>((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw const PostNotFoundException();
        if (snap.data()?['status'] == PostStatus.claimed.name) {
          throw const AlreadyClaimedException();
        }
        tx.update(ref, {
          'status': PostStatus.claimed.name,
          'claimedBy': userId,
          'claimedAt': FieldValue.serverTimestamp(),
        });
      });
    } on AlreadyClaimedException {
      rethrow;
    } on PostNotFoundException {
      rethrow;
    } on FirebaseException catch (e) {
      // A rules rejection here usually means it was claimed in the meantime.
      if (e.code == 'permission-denied') throw const AlreadyClaimedException();
      throw PostFailure(_message(e));
    }
  }

  String _message(Object e) =>
      e is FirebaseException ? (e.message ?? e.code) : e.toString();
}
