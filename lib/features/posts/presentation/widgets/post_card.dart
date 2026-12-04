import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/post.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.isMine,
    required this.isClaiming,
    required this.onClaim,
  });

  final Post post;
  final bool isMine;
  final bool isClaiming;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final claimed = post.isClaimed;
    final typeColor = post.type == PostType.lost ? AppColors.lost : AppColors.found;

    return Opacity(
      opacity: claimed ? 0.6 : 1,
      child: Card(
        color: claimed ? const Color(0xFFF1F3F5) : Colors.white,
        clipBehavior: Clip.antiAlias, // rounds the coloured left strip
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: claimed ? AppColors.claimed : typeColor,
                width: 5,
              ),
            ),
          ),
          padding: const EdgeInsets.all(Gap.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Pill(label: post.type.label, color: typeColor),
                  const SizedBox(width: Gap.sm),
                  _Pill(label: post.category.label, color: theme.colorScheme.primary),
                  const Spacer(),
                  if (claimed)
                    const _Pill(label: 'CLAIMED', color: AppColors.claimed, filled: true),
                ],
              ),
              const SizedBox(height: Gap.sm),
              Text(
                post.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  decoration: claimed ? TextDecoration.lineThrough : null,
                ),
              ),
              if (post.description.isNotEmpty) ...[
                const SizedBox(height: Gap.xs),
                Text(
                  post.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: Gap.sm),
              Row(
                children: [
                  Icon(Icons.place_outlined, size: 16, color: theme.colorScheme.outline),
                  const SizedBox(width: Gap.xs),
                  Expanded(
                    child: Text(
                      '${post.location} · ${post.authorName} · ${formatDate(post.createdAt)}',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (!claimed && !isMine) ...[
                const SizedBox(height: Gap.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: isClaiming ? null : onClaim,
                    child: isClaiming
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Claim'),
                  ),
                ),
              ],
              if (!claimed && isMine) ...[
                const SizedBox(height: Gap.sm),
                Text('Your post', style: theme.textTheme.labelMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.filled = false});
  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: filled ? Colors.white : color,
        ),
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Deterministic date format (keeps golden tests stable).
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';
