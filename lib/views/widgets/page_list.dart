import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';

class PageList extends StatelessWidget {
  const PageList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: children.length,
      separatorBuilder: (context, index) =>
          SizedBox(height: AppSpacing.of(context).medium),
      itemBuilder: (context, index) => children[index],
    );
  }
}
