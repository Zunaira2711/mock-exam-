import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/post.dart';
import '../../domain/usecases/post_usecases.dart';

enum CreatePostStatus { idle, submitting, success, error }

class CreatePostState extends Equatable {
  const CreatePostState({this.status = CreatePostStatus.idle, this.error});
  final CreatePostStatus status;
  final String? error;
  @override
  List<Object?> get props => [status, error];
}

class CreatePostCubit extends Cubit<CreatePostState> {
  CreatePostCubit({required CreatePost createPost, required this.user})
      : _createPost = createPost,
        super(const CreatePostState());

  final CreatePost _createPost;
  final AppUser user;

  Future<void> submit({
    required String title,
    required String description,
    required PostCategory category,
    required String location,
    required PostType type,
  }) async {
    emit(const CreatePostState(status: CreatePostStatus.submitting));
    try {
      await _createPost(NewPost(
        title: title,
        description: description,
        category: category,
        location: location,
        type: type,
        authorId: user.id,
        authorName: user.displayName,
      ));
      emit(const CreatePostState(status: CreatePostStatus.success));
    } catch (e) {
      emit(CreatePostState(status: CreatePostStatus.error, error: e.toString()));
    }
  }
}
