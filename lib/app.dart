import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/state_views.dart';
import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/posts/domain/repositories/post_repository.dart';
import 'features/posts/domain/usecases/post_usecases.dart';
import 'features/posts/presentation/cubit/create_post_cubit.dart';
import 'features/posts/presentation/cubit/posts_cubit.dart';
import 'features/posts/presentation/pages/create_post_page.dart';
import 'features/posts/presentation/pages/posts_page.dart';

/// Composition root: receives repository implementations from main.dart
/// so nothing below this point depends on Firebase directly.
class LostFoundApp extends StatelessWidget {
  const LostFoundApp({
    super.key,
    required this.authRepository,
    required this.postRepository,
  });

  final AuthRepository authRepository;
  final PostRepository postRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: postRepository),
      ],
      child: BlocProvider(
        create: (_) => AuthCubit(
          watchAuthState: WatchAuthState(authRepository),
          signIn: SignIn(authRepository),
          signUp: SignUp(authRepository),
          signOut: SignOut(authRepository),
        )..start(),
        child: MaterialApp(
          title: 'Lost & Found',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (a, b) => a.runtimeType != b.runtimeType || b is Authenticated,
      builder: (context, state) => switch (state) {
        AuthLoading() => const Scaffold(body: LoadingView()),
        Unauthenticated() => const LoginPage(),
        Authenticated(:final user) => _Home(key: ValueKey(user.id), user: user),
      },
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PostRepository>();
    return BlocProvider(
      create: (_) => PostsCubit(
        watchPosts: WatchPosts(repo),
        claimPost: ClaimPost(repo),
        currentUserId: user.id,
      )..start(),
      child: Builder(
        builder: (context) => PostsPage(
          onSignOut: () => context.read<AuthCubit>().signOut(),
          onNewPost: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider(
                create: (_) =>
                    CreatePostCubit(createPost: CreatePost(repo), user: user),
                child: const CreatePostPage(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
