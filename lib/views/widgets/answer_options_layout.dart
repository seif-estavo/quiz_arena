import 'package:flutter/material.dart';

import 'responsive_card_layout.dart';

class AnswerOptionsLayout extends StatelessWidget {
  const AnswerOptionsLayout({super.key, required this.options})
    : assert(options.length == 4);

  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    return ResponsiveCardLayout(children: options);
  }
}
