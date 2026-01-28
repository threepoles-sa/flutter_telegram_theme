import 'package:flutter/material.dart';

class BenefitsSection extends StatelessWidget {
  const BenefitsSection({required this.benefits, super.key});

  final List<String> benefits;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        ...benefits.map(
          (String benefit) => Text(
            benefit,
            style: const TextStyle(
              fontSize: 20
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}
