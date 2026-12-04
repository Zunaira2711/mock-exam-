import 'package:lost_found/features/posts/domain/entities/post.dart';

Post makePost({
  String id = 'p1',
  String title = 'Blue water bottle',
  PostStatus status = PostStatus.open,
  String authorId = 'author',
  PostType type = PostType.found,
  PostCategory category = PostCategory.bottle,
  String location = 'Library',
  DateTime? createdAt,
}) =>
    Post(
      id: id,
      title: title,
      description: 'Steel bottle with stickers',
      category: category,
      location: location,
      type: type,
      status: status,
      authorId: authorId,
      authorName: 'Ali',
      createdAt: createdAt ?? DateTime(2026, 12, 1),
      claimedBy: status == PostStatus.claimed ? 'someone' : null,
    );

final seedPosts = <Post>[
  makePost(
    id: '1',
    title: 'Student ID card — Fatima K.',
    category: PostCategory.idCard,
    location: 'Tabba Academic Block',
    createdAt: DateTime(2026, 12, 3),
  ),
  makePost(
    id: '2',
    title: 'Black umbrella',
    type: PostType.lost,
    category: PostCategory.umbrella,
    location: 'Main cafeteria',
    createdAt: DateTime(2026, 12, 2),
  ),
  makePost(
    id: '3',
    title: 'USB-C laptop charger',
    category: PostCategory.charger,
    location: 'Library 2nd floor',
    status: PostStatus.claimed,
    createdAt: DateTime(2026, 11, 30),
  ),
  makePost(
    id: '4',
    title: 'Grey water bottle',
    type: PostType.lost,
    authorId: 'me',
    location: 'Sports complex',
    createdAt: DateTime(2026, 11, 29),
  ),
];
