import 'package:flutter/material.dart';

/// Wraps content with the global background image used across the app.
class BackgroundContainer extends StatelessWidget {
  final Widget child;
  final Color overlayColor;

  const BackgroundContainer({
    super.key,
    required this.child,
    this.overlayColor = const Color(0x99000000),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/background.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Container(color: overlayColor),
        child,
      ],
    );
  }
}
