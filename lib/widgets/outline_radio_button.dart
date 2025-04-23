import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class OutlineRadioButton<T> extends StatelessWidget {
  final T value;
  final T? groupValue;
  final ValueChanged<T> onChanged;
  final double radius;
  final Color color;
  final bool isSelected;
  final double width;

  const OutlineRadioButton({
    required this.value,
    required this.groupValue,
    required this.onChanged,
    super.key,
    this.radius = 10,
    this.color = kPrimaryColor,
  })  : isSelected = value == groupValue,
        width = (radius * 2) - (value == groupValue ? 8 : 4);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
        child: GestureDetector(
          onTap: () {
            onChanged(this.value);
          },
          child: AnimatedContainer(
            height: this.radius * 2,
            width: this.radius * 2,
            duration: kThemeAnimationDuration,
            decoration: ShapeDecoration(
              shape: const CircleBorder(),
              color: isSelected ? color : kWhiteColor200,
            ),
            child: Center(
              child: AnimatedContainer(
                duration: kThemeAnimationDuration,
                height: width,
                width: width,
                decoration: const ShapeDecoration(
                  shape: CircleBorder(),
                  color: kWhiteColor,
                ),
              ),
            ),
          ),
        ),
      );
}
