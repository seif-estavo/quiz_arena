import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';

class ResponsiveCardLayout extends StatelessWidget {
  const ResponsiveCardLayout({super.key, required this.children});

  final List<Widget> children;

  static const tabletMinimumSide = 600;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final spacing = AppSpacing.of(context);
    final twoColumns =
        size.shortestSide >= tabletMinimumSide || size.width > size.height;

    if (!twoColumns) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.medium,
        children: children,
      );
    }
    return Column(
      spacing: spacing.medium,
      children: [
        for (var index = 0; index < children.length; index += 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.medium,
            children: [
              Expanded(child: children[index]),
              Expanded(
                child: index + 1 < children.length
                    ? children[index + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}
