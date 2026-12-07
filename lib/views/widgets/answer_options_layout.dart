import 'package:flutter/material.dart';

class AnswerOptionsLayout extends StatelessWidget {
  const AnswerOptionsLayout({super.key, required this.options})
    : assert(options.length == 4);

  final List<Widget> options;

  // Layout breakpoint in logical pixels, not spacing between widgets.
  static const _tabletMinimumSide = 600;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.shortestSide >= _tabletMinimumSide;
    final isLandscape = size.width > size.height;

    if (isTablet || isLandscape) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: options[0]),
              Expanded(child: options[1]),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: options[2]),
              Expanded(child: options[3]),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: options,
    );
  }
}
