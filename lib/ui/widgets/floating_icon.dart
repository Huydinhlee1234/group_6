// lib/ui/widgets/floating_icon.dart
import 'package:flutter/material.dart';
import 'dart:ui';

class FloatingIcon extends StatelessWidget {
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final IconData icon;
  final double size;      // Kích thước vòng tròn mờ
  final double iconSize;  // Kích thước icon bên trong

  const FloatingIcon({
    super.key,
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.icon,
    required this.size,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
                icon,
                color: Colors.white.withOpacity(0.8),
                size: iconSize
            ),
          ),
        ),
      ),
    );
  }
}