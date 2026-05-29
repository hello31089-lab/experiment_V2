import 'package:flutter/widgets.dart';

/// Layout breakpoints for phone, tablet, and desktop widths.
class AppBreakpoints {
  const AppBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;

  static bool isMobile(double width) => width < tablet;

  static bool isTablet(double width) => width >= tablet && width < desktop;

  static bool isDesktop(double width) => width >= desktop;

  static bool useNavigationRail(double width) => width >= desktop;

  static int eventGridColumns(double width) {
    if (width >= desktop) {
      return 3;
    }
    if (width >= tablet) {
      return 2;
    }
    return 1;
  }
}

/// Reads the current viewport width from [MediaQuery].
double viewportWidthOf(BuildContext context) {
  return MediaQuery.sizeOf(context).width;
}
