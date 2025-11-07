import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double rating; // current value
  final int starCount;
  final ValueChanged<double> onChanged;
  final Color activeColor;
  final Color inactiveColor;

  const RatingStars({
    super.key,
    required this.rating,
    required this.onChanged,
    this.starCount = 5,
    this.activeColor = const Color(0xFF5D4037),
    this.inactiveColor = const Color(0xFFBCAAA4),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(starCount, (index) {
        final value = index + 1;
        return IconButton(
          iconSize: 32,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40),
          onPressed: () => onChanged(value.toDouble()),
          icon: Icon(
            value <= rating ? Icons.star : Icons.star_border,
            color: value <= rating ? activeColor : inactiveColor,
          ),
        );
      }),
    );
  }
}
