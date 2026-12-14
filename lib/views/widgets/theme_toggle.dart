import 'package:flutter/material.dart';

/// Lets any screen switch between light and dark, including screens opened
/// by voice.
class ThemeToggle extends InheritedWidget {
  const ThemeToggle({super.key, required this.toggle, required super.child});

  final VoidCallback toggle;

  static VoidCallback of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ThemeToggle>()!.toggle;

  @override
  bool updateShouldNotify(ThemeToggle oldWidget) => false;
}
