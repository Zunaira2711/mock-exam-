import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/post.dart';
import '../cubit/create_post_cubit.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  PostCategory _category = PostCategory.other;
  PostType _type = PostType.lost;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<CreatePostCubit>().submit(
          title: _title.text,
          description: _description.text,
          category: _category,
          location: _location.text,
          type: _type,
        );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreatePostCubit, CreatePostState>(
      listener: (context, state) {
        if (state.status == CreatePostStatus.success) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Posted!')));
          Navigator.of(context).pop();
        } else if (state.status == CreatePostStatus.error) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error ?? 'Failed to post.')));
        }
      },
      builder: (context, state) {
        final submitting = state.status == CreatePostStatus.submitting;
        return Scaffold(
          appBar: AppBar(title: const Text('Post an item')),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(Gap.md),
              children: [
                SegmentedButton<PostType>(
                  segments: const [
                    ButtonSegment(
                        value: PostType.lost,
                        label: Text('Lost it'),
                        icon: Icon(Icons.search)),
                    ButtonSegment(
                        value: PostType.found,
                        label: Text('Found it'),
                        icon: Icon(Icons.volunteer_activism_outlined)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                ),
                const SizedBox(height: Gap.md),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                const SizedBox(height: Gap.md),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: Gap.md),
                DropdownButtonFormField<PostCategory>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in PostCategory.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (c) => setState(() => _category = c ?? _category),
                ),
                const SizedBox(height: Gap.md),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g. Library 2nd floor, Main campus',
                  ),
                  validator: _required,
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: submitting ? null : _submit,
                  child: submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Post'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
