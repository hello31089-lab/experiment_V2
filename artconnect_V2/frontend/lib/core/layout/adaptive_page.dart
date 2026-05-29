import 'package:flutter/material.dart';

import 'breakpoints.dart';

/// Centers page content and limits width on large screens.
class AdaptivePage extends StatelessWidget {
  const AdaptivePage({required this.child, this.maxWidth = 1200, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Picks list or grid layout for event cards depending on viewport width.
class AdaptiveEventList extends StatelessWidget {
  const AdaptiveEventList({
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.fromLTRB(12, 8, 12, 20),
    super.key,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final width = viewportWidthOf(context);
    final columns = AppBreakpoints.eventGridColumns(width);

    if (columns == 1) {
      return ListView.separated(
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: itemBuilder,
      );
    }

    return GridView.builder(
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: columns >= 3 ? 1.55 : 1.18,
      ),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
