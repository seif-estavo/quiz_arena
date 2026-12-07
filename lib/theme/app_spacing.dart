import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.small = 8,
    this.medium = 16,
    this.large = 24,
    this.page = 24,
    this.formMaxWidth = 640,
    this.contentMaxWidth = 1120,
    this.heroSize = 40,
  });

  final double small;
  final double medium;
  final double large;
  final double page;
  final double formMaxWidth;
  final double contentMaxWidth;
  final double heroSize;

  static AppSpacing of(BuildContext context) =>
      Theme.of(context).extension<AppSpacing>()!;

  @override
  AppSpacing copyWith({
    double? small,
    double? medium,
    double? large,
    double? page,
    double? formMaxWidth,
    double? contentMaxWidth,
    double? heroSize,
  }) => AppSpacing(
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    page: page ?? this.page,
    formMaxWidth: formMaxWidth ?? this.formMaxWidth,
    contentMaxWidth: contentMaxWidth ?? this.contentMaxWidth,
    heroSize: heroSize ?? this.heroSize,
  );

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      small: lerpDouble(small, other.small, t)!,
      medium: lerpDouble(medium, other.medium, t)!,
      large: lerpDouble(large, other.large, t)!,
      page: lerpDouble(page, other.page, t)!,
      formMaxWidth: lerpDouble(formMaxWidth, other.formMaxWidth, t)!,
      contentMaxWidth: lerpDouble(contentMaxWidth, other.contentMaxWidth, t)!,
      heroSize: lerpDouble(heroSize, other.heroSize, t)!,
    );
  }
}
