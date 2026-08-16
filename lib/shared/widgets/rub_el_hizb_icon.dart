import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

class RubElHizbIcon extends StatelessWidget {
  final String number;
  final double size;
  final Color color;

  const RubElHizbIcon({
    super.key,
    required this.number,
    this.size = 44,
    this.color = AppColors.accentLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
        color: color.withOpacity(0.12),
      ),
      child: Text(
        number,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}
