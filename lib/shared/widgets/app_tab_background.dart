import 'package:flutter/material.dart';

class AppTabBackground extends StatelessWidget {
  const AppTabBackground({super.key, required this.child});

  final Widget child;

  static const assetPath = 'assets/images/home/backgroud_home_A.png';

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
      child,
    ],
  );
}
