import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class PlanBenefitItem extends StatelessWidget {
  const PlanBenefitItem({required this.benefit, super.key});

  final String benefit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        const Icon(Icons.star, color: kPrimaryColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            benefit,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: kBlackColor, height: 1.4),
          ),
        ),
      ],
    ),
  );
}
