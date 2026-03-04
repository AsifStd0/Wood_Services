import 'package:flutter/material.dart';

class ScreenBreakpoints {
  ScreenBreakpoints._();

  static const double mobile = 600;
  static const double tablet = 1024;
  static const double desktop = 1024;

  static bool isMobile(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width < mobile;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobile && width < tablet;
  }

  static bool isDesktop(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= desktop;
  }

  static String getScreenType(BuildContext context) {
    if (isMobile(context)) return 'mobile';
    if (isTablet(context)) return 'tablet';
    return 'desktop';
  }

  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }
}
