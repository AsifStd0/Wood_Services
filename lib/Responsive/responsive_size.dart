import 'package:flutter/material.dart';

class ResponsiveSize {
  ResponsiveSize._();

  static double width(BuildContext context, double value) {
    final screenWidth = MediaQuery.of(context).size.width;
    final designWidth = 375.0;
    return (value / designWidth) * screenWidth;
  }

  static double height(BuildContext context, double value) {
    final screenHeight = MediaQuery.of(context).size.height;
    final designHeight = 812.0;
    return (value / designHeight) * screenHeight;
  }

  static double fontSize(BuildContext context, double fontSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final designWidth = 375.0;
    final scaleFactor = screenWidth / designWidth;
    final clampedScale = scaleFactor.clamp(0.8, 1.2);
    return fontSize * clampedScale;
  }

  static double padding(BuildContext context, double value) {
    return width(context, value);
  }

  static double margin(BuildContext context, double value) {
    return width(context, value);
  }

  static double spacing(BuildContext context, double value) {
    return width(context, value);
  }

  static double radius(BuildContext context, double value) {
    return width(context, value);
  }

  static EdgeInsets paddingAll(BuildContext context, double value) {
    final paddingValue = padding(context, value);
    return EdgeInsets.all(paddingValue);
  }

  static EdgeInsets paddingSymmetric(
    BuildContext context, {
    double? horizontal,
    double? vertical,
  }) {
    return EdgeInsets.symmetric(
      horizontal: horizontal != null ? padding(context, horizontal) : 0,
      vertical: vertical != null ? padding(context, vertical) : 0,
    );
  }

  static EdgeInsets paddingOnly(
    BuildContext context, {
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return EdgeInsets.only(
      left: left != null ? padding(context, left) : 0,
      top: top != null ? padding(context, top) : 0,
      right: right != null ? padding(context, right) : 0,
      bottom: bottom != null ? padding(context, bottom) : 0,
    );
  }

  static EdgeInsets marginAll(BuildContext context, double value) {
    return paddingAll(context, value);
  }

  static EdgeInsets marginSymmetric(
    BuildContext context, {
    double? horizontal,
    double? vertical,
  }) {
    return paddingSymmetric(context, horizontal: horizontal, vertical: vertical);
  }

  static EdgeInsets marginOnly(
    BuildContext context, {
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return paddingOnly(
      context,
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    );
  }

  static BorderRadius borderRadius(BuildContext context, double radius) {
    return BorderRadius.circular(ResponsiveSize.radius(context, radius));
  }
}
