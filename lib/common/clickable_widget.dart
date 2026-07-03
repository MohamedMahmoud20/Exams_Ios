import 'package:flutter/material.dart';

import '../app_manager/local_data.dart';

class ClickableWidget extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const ClickableWidget({
    super.key,
    required this.onTap, required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: transparentColor,
      highlightColor: transparentColor,
      hoverColor: transparentColor ,
      focusColor: transparentColor,
      onTap: onTap,
      child: child
    );
  }
}
