import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/post_usecases.dart';

enum PostsStatus { loading, loaded, empty, error }

enum StatusFilter {
  open('Open'),
  claimed('Claimed'),
  all('All');

  const StatusFilter(this.label);
  final String label;
}

class PostsState extends Equatable {
  const PostsState({
    this.status = PostsStatus.loading,
    this.allPosts = const [],
    this.visiblePosts = const [],
    this.category,
    this.statusFilter = StatusFilter.open,
    this.query = '',
    this.claimingId,
    this.errorMessage,
    this.message,
  });

  final PostsStatus status;
  final List<Post> allPosts;
  final List<Post> visiblePosts;

  /// null = all categories.
  final PostCategory? category;
  final StatusFilter statusFilter;
  final String query;

  /// Id of the post currently being claimed (to show a spinner on its button).
  final String? claimingId;
  final String? errorMessage;

  /// One-off message for a SnackBar (claim result).
  final String? message;

  static const _unset = Object();

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? allPosts,
    List<Post>? visiblePosts,
    Object? category = _unset,
    StatusFilter? statusFilter,
    String? query,
    Object? claimingId = _unset,
    Object? errorMessage = _unset,
    Object? message = _unset,
  }) {
    return PostsState(
      status: status ?? this.status,
      allPosts: allPosts ?? this.allPosts,
      visiblePosts: visiblePosts ?? this.visiblePosts,
      category: identical(category, _unset) ? this.category : category as PostCategory?,
      statusFilter: statusFilter ?? this.statusFilter,
      query: query ?? this.query,
      claimingId: identical(claimingId, _unset) ? this.claimingId : claimingId as String?,
      errorMessage:
          identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
      message: identical(message, _unset) ? this.message : message as String?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allPosts,
        visiblePosts,
        category,
        statusFilter,
        query,
        claimingId,
        errorMessage,
        message,
      ];
}

class PostsCubit extends Cubit<PostsState> {
  PostsCubit({
    required WatchPosts watchPosts,
    required ClaimPost claimPost,
    required this.currentUserId,
  })  : _watchPosts = watchPosts,
        _claimPost = claimPost,
        super(const PostsState());

  final WatchPosts _watchPosts;
  final ClaimPost _claimPost;
  final String currentUserId;
  StreamSubscription<List<Post>>? _sub;
  bool _hasData = false;

  void start() {
    _sub?.cancel();
    emit(state.copyWith(status: PostsStatus.loading, errorMessage: null));
    _hasData = false;
    _sub = _watchPosts().listen(
      (posts) {
        _hasData = true;
        _applyFilters(state.copyWith(allPosts: posts));
      },
      onError: (Object e) => emit(state.copyWith(
        status: PostsStatus.error,
        errorMessage: e.toString(),
      )),
    );
  }

  void setCategory(PostCategory? category) =>
      _applyFilters(state.copyWith(category: category));

  void setStatusFilter(StatusFilter filter) =>
      _applyFilters(state.copyWith(statusFilter: filter));

  void setQuery(String query) => _applyFilters(state.copyWith(query: query));

  Future<void> claim(Post post) async {
    if (state.claimingId != null) return;
    emit(state.copyWith(claimingId: post.id, message: null));
    try {
      await _claimPost(post: post, userId: currentUserId);
      emit(state.copyWith(
        claimingId: null,
        message: 'You claimed "${post.title}".',
      ));
    } on AlreadyClaimedException {
      emit(state.copyWith(
        claimingId: null,
        message: 'Too late — someone already claimed this item.',
      ));
    } on CannotClaimOwnPostException {
      emit(state.copyWith(
        claimingId: null,
        message: 'You can\'t claim your own post.',
      ));
    } catch (e) {
      emit(state.copyWith(claimingId: null, message: 'Claim failed: $e'));
    }
  }

  void clearMessage() => emit(state.copyWith(message: null));

  void _applyFilters(PostsState s) {
    // Before the first snapshot arrives, keep showing loading/error.
    if (!_hasData) {
      emit(s);
      return;
    }
    final q = s.query.trim().toLowerCase();
    final visible = s.allPosts.where((p) {
      final statusOk = switch (s.statusFilter) {
        StatusFilter.open => !p.isClaimed,
        StatusFilter.claimed => p.isClaimed,
        StatusFilter.all => true,
      };
      final categoryOk = s.category == null || p.category == s.category;
      final queryOk = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.location.toLowerCase().contains(q);
      return statusOk && categoryOk && queryOk;
    }).toList();

    emit(s.copyWith(
      visiblePosts: visible,
      status: visible.isEmpty ? PostsStatus.empty : PostsStatus.loaded,
      errorMessage: null,
    ));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
