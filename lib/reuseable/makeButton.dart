import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class Makebutton extends StatelessWidget {
  const Makebutton({
    super.key,
    required this.assetPath,
    required this.onPressed,
    this.size = 48,
  });
  final String assetPath;
  final VoidCallback? onPressed;
  final double size;

  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Image.asset(assetPath, width: size, height: size),
      ),
    );
  }
}
