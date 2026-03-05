class ResponsiveConfig {
  ResponsiveConfig._();

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  static const double designWidth = 375;
  static const double designHeight = 812;
  static const double baseSpacing = 4.0;

  static const Map<String, double> spacing = {
    'xs': 4.0,
    'sm': 8.0,
    'md': 16.0,
    'lg': 24.0,
    'xl': 32.0,
    '2xl': 48.0,
    '3xl': 64.0,
  };

  static const Map<String, double> fontSize = {
    'xs': 10.0,
    'sm': 12.0,
    'base': 14.0,
    'md': 16.0,
    'lg': 18.0,
    'xl': 20.0,
    '2xl': 24.0,
    '3xl': 30.0,
    '4xl': 36.0,
    '5xl': 48.0,
  };

  static const Map<String, double> radius = {
    'none': 0.0,
    'sm': 4.0,
    'md': 8.0,
    'lg': 12.0,
    'xl': 16.0,
    '2xl': 20.0,
    'full': 9999.0,
  };

  static ScreenType getScreenType(double width) {
    if (width < mobileBreakpoint) {
      return ScreenType.mobile;
    } else if (width < tabletBreakpoint) {
      return ScreenType.tablet;
    } else if (width < desktopBreakpoint) {
      return ScreenType.desktop;
    } else {
      return ScreenType.largeDesktop;
    }
  }

  static bool isMobile(double width) => width < mobileBreakpoint;

  static bool isTablet(double width) =>
      width >= mobileBreakpoint && width < tabletBreakpoint;

  static bool isDesktop(double width) =>
      width >= tabletBreakpoint && width < desktopBreakpoint;

  static bool isLargeDesktop(double width) => width >= desktopBreakpoint;
}

enum ScreenType { mobile, tablet, desktop, largeDesktop }

extension ScreenTypeExtension on ScreenType {
  int get columns {
    switch (this) {
      case ScreenType.mobile:
        return 1;
      case ScreenType.tablet:
        return 2;
      case ScreenType.desktop:
        return 3;
      case ScreenType.largeDesktop:
        return 4;
    }
  }

  double get padding {
    switch (this) {
      case ScreenType.mobile:
        return 16.0;
      case ScreenType.tablet:
        return 24.0;
      case ScreenType.desktop:
        return 32.0;
      case ScreenType.largeDesktop:
        return 48.0;
    }
  }
}
