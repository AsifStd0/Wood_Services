import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_size.dart';
import 'package:wood_service/Responsive/screen_breakpoints.dart';

extension ResponsiveContextExtension on BuildContext {
  bool get isMobile => ScreenBreakpoints.isMobile(this);

  bool get isTablet => ScreenBreakpoints.isTablet(this);

  bool get isDesktop => ScreenBreakpoints.isDesktop(this);

  double wp(double percentage) {
    final screenWidth = MediaQuery.of(this).size.width;
    return (screenWidth * percentage) / 100;
  }

  double hp(double percentage) {
    final screenHeight = MediaQuery.of(this).size.height;
    return (screenHeight * percentage) / 100;
  }

  double w(double value) => ResponsiveSize.width(this, value);

  double h(double value) => ResponsiveSize.height(this, value);

  double sp(double fontSize) => ResponsiveSize.fontSize(this, fontSize);

  T responsiveValue<T>({
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    if (isMobile) return mobile;
    if (isTablet) return tablet;
    return desktop;
  }

  EdgeInsets paddingAll(double value) => ResponsiveSize.paddingAll(this, value);

  EdgeInsets paddingSym({double? horizontal, double? vertical}) =>
      ResponsiveSize.paddingSymmetric(
        this,
        horizontal: horizontal,
        vertical: vertical,
      );

  EdgeInsets paddingOnly({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) =>
      ResponsiveSize.paddingOnly(
        this,
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      );

  EdgeInsets marginAll(double value) => ResponsiveSize.marginAll(this, value);

  EdgeInsets marginSym({double? horizontal, double? vertical}) =>
      ResponsiveSize.marginSymmetric(
        this,
        horizontal: horizontal,
        vertical: vertical,
      );

  EdgeInsets marginOnly({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) =>
      ResponsiveSize.marginOnly(
        this,
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      );

  BorderRadius borderRadius(double radius) =>
      ResponsiveSize.borderRadius(this, radius);

  double r(double value) => ResponsiveSize.radius(this, value);

  double get screenWidth => MediaQuery.of(this).size.width;

  double get screenHeight => MediaQuery.of(this).size.height;
}
