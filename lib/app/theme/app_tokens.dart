import 'package:flutter/material.dart';

class AppBreakpoints {
  static const compact = 720.0;
  static const wide = 900.0;
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;

  static double pageHorizontal(BuildContext context) {
    return MediaQuery.sizeOf(context).width < AppBreakpoints.compact ? 16 : 44;
  }

  static double pageTop(BuildContext context) {
    return MediaQuery.sizeOf(context).width < AppBreakpoints.compact ? 20 : 42;
  }
}

class AppRadii {
  static const sm = 4.0;
  static const md = 6.0;
  static const lg = 8.0;

  static BorderRadius get smRadius => BorderRadius.circular(sm);
  static BorderRadius get mdRadius => BorderRadius.circular(md);
  static BorderRadius get lgRadius => BorderRadius.circular(lg);
}

class AppControlSize {
  static const iconButton = 40.0;
  static const sidebarItem = 42.0;
  static const searchHeight = 40.0;
}
