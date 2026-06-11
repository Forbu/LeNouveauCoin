import 'package:flutter/material.dart';
import '../../shared/theme/spacing.dart';

/// Centered content column with a max width and horizontal gutters.
/// Use for everything that should breathe — the editorial column.
class CenteredContent extends StatelessWidget {
  const CenteredContent({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.contentMaxWidth,
    this.gutter = AppSpacing.pageGutterH,
  });

  final Widget child;
  final double maxWidth;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: child,
        ),
      ),
    );
  }
}
