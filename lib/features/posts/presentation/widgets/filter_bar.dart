import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/post.dart';
import '../cubit/posts_cubit.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PostsCubit>();
    return BlocBuilder<PostsCubit, PostsState>(
      buildWhen: (a, b) =>
          a.category != b.category || a.statusFilter != b.statusFilter,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.md, Gap.sm, Gap.md, Gap.sm),
              child: TextField(
                onChanged: cubit.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Search title, description or place',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.md),
              child: SegmentedButton<StatusFilter>(
                segments: [
                  for (final f in StatusFilter.values)
                    ButtonSegment(value: f, label: Text(f.label)),
                ],
                selected: {state.statusFilter},
                showSelectedIcon: false,
                onSelectionChanged: (s) => cubit.setStatusFilter(s.first),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: Gap.sm),
                children: [
                  _chip('All categories', state.category == null,
                      () => cubit.setCategory(null)),
                  for (final c in PostCategory.values)
                    _chip(c.label, state.category == c, () => cubit.setCategory(c)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: Gap.sm),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          visualDensity: VisualDensity.compact,
        ),
      );
}
