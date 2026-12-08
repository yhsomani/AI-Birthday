import 'package:flutter/material.dart';

import '../tokens/app_palette.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_space.dart';

/// Section heading shared by the Dashboard, People, Calendar and Settings flows.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.isAccent = false,
    this.trailing,
  });

  final String title;
  final int? count;
  final bool isAccent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  color: isAccent ? palette.primary : palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: AppSpace.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isAccent
                      ? palette.primaryContainer
                      : palette.surfaceAlt,
                  borderRadius: AppRadius.roundedSm,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.xs,
                  ),
                  child: Text(
                    '$count',
                    style: textTheme.labelMedium?.copyWith(
                      color: isAccent
                          ? palette.onPrimaryContainer
                          : palette.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: AppSpace.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
