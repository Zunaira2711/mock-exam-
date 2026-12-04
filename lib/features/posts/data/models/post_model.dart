import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/post.dart';

/// Maps between Firestore documents and the domain [Post] entity.
class PostModel {
  static Post fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final createdAt = d['createdAt'];
    return Post(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      category: _enumByName(PostCategory.values, d['category'], PostCategory.other),
      location: (d['location'] as String?) ?? '',
      type: _enumByName(PostType.values, d['type'], PostType.lost),
      status: _enumByName(PostStatus.values, d['status'], PostStatus.open),
      authorId: (d['authorId'] as String?) ?? '',
      authorName: (d['authorName'] as String?) ?? 'Student',
      // serverTimestamp() is null on the local (pending) snapshot.
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
      claimedBy: d['claimedBy'] as String?,
    );
  }

  static Map<String, dynamic> toCreateMap(NewPost p) => {
        'title': p.title.trim(),
        'description': p.description.trim(),
        'category': p.category.name,
        'location': p.location.trim(),
        'type': p.type.name,
        'status': PostStatus.open.name,
        'authorId': p.authorId,
        'authorName': p.authorName,
        'claimedBy': null,
        'createdAt': FieldValue.serverTimestamp(),
      };

  static T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}
