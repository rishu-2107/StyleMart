import 'package:flutter/material.dart';

class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  final String? backgroundImagePath;
  final Color? overlayColor;

  const BackgroundWrapper({
    super.key,
    required this.child,
    this.backgroundImagePath,
    this.overlayColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (backgroundImagePath != null)
          Image.asset(
            backgroundImagePath!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          )
        else
          Image.asset(
            'assets/images/b.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

        Container(
          color: overlayColor ?? Colors.black.withOpacity(0.3),
        ),
        child,
      ],
    );
  }
}