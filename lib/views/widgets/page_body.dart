import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.isForm = false});

  final Widget child;
  final bool isForm;

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.of(context);
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isForm ? spacing.formMaxWidth : spacing.contentMaxWidth,
          ),
          child: Padding(padding: EdgeInsets.all(spacing.page), child: child),
        ),
      ),
    );
  }
}
