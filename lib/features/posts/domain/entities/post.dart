import 'package:equatable/equatable.dart';

/// Whether the poster lost the item or found it.
enum PostType {
  lost('Lost'),
  found('Found');

  const PostType(this.label);
  final String label;
}

enum PostStatus { open, claimed }

enum PostCategory {
  idCard('ID Card'),
  bottle('Water Bottle'),
  charger('Charger'),
  umbrella('Umbrella'),
  electronics('Electronics'),
  books('Books & Notes'),
  other('Other');

  const PostCategory(this.label);
  final String label;
}

/// Pure-Dart entity. No Flutter, Firebase or JSON in here.
class Post extends Equatable {
  const Post({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.type,
    required this.status,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
    this.claimedBy,
  });

  final String id;
  final String title;
  final String description;
  final PostCategory category;
  final String location;
  final PostType type;
  final PostStatus status;
  final String authorId;
  final String authorName;
  final DateTime createdAt;
  final String? claimedBy;

  bool get isClaimed => status == PostStatus.claimed;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        location,
        type,
        status,
        authorId,
        authorName,
        createdAt,
        claimedBy,
      ];
}

/// Input for creating a post (id/status/createdAt are assigned by the backend).
class NewPost extends Equatable {
  const NewPost({
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.type,
    required this.authorId,
    required this.authorName,
  });

  final String title;
  final String description;
  final PostCategory category;
  final String location;
  final PostType type;
  final String authorId;
  final String authorName;

  @override
  List<Object?> get props =>
      [title, description, category, location, type, authorId, authorName];
}
