import 'package:flutter/material.dart';

import '../main.dart';
class RoutesManager {
  static Route<T> _fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      opaque: true,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut, reverseCurve: Curves.easeIn,);
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }

  static void navigatorPush(BuildContext context, Widget widget) {
    Navigator.of(context).push(_fadeRoute(widget));
  }

  /// Pushes [widget] and returns the value passed to [Navigator.pop] (e.g. payment result).
  static Future<T?> navigatorPushResult<T>(BuildContext context, Widget widget, {bool rootNavigator = false}) {
    final navigator = Navigator.of(context, rootNavigator: rootNavigator);
    return navigator.push<T>(_fadeRoute(widget));
  }

  static void navigatorReplace(BuildContext context, Widget widget) {
    Navigator.of(context).pushReplacement(_fadeRoute(widget));
  }

  static void navigatorAndRemove(BuildContext context, Widget widget) {
    Navigator.of(context).pushAndRemoveUntil(_fadeRoute(widget), (route) => false,);
  }

  /// Navigate to [widget] and clear stack using the root/main navigator (e.g. after logout).
  static void navigatorAndRemoveToRoot(Widget widget) {
    mainNavigatorKey.currentState?.pushAndRemoveUntil(_fadeRoute(widget), (route) => false);
  }

  static void pop(BuildContext context) {
    Navigator.of(context).pop();
  }

  static void popUntil(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  static void navigatorPushNamed(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.of(context).pushNamed(routeName, arguments: arguments);
  }

  static void navigatorReplaceNamed(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.of(context).pushReplacementNamed(routeName, arguments: arguments);
  }

  static void navigatorWithoutNavBar(BuildContext context, Widget widget) {
    final navigator = mainNavigatorKey.currentState ?? Navigator.of(context);
    navigator.push(_fadeRoute(widget));
  }
}