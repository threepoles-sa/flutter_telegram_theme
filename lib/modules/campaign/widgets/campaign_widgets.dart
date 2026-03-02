import 'package:flutter/material.dart';

class CampaignTile extends StatelessWidget {
  final String title;

  const CampaignTile({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(title));
  }
}
