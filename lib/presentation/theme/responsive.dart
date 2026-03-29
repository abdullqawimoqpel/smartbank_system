import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isCompact(BuildContext context) => width(context) < 360;
  static bool isSmall(BuildContext context) => width(context) < 400;

  static double scale(
    BuildContext context,
    double size, {
    double baseWidth = 375,
    double minFactor = 0.85,
    double maxFactor = 1.1,
  }) {
    final ratio = width(context) / baseWidth;
    final scaled = size * ratio;
    return scaled.clamp(size * minFactor, size * maxFactor);
  }
}
