import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class ImportOptionTile extends StatelessWidget {
  final VoidCallback onTap;

  const ImportOptionTile({required this.onTap, super.key});

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(Icons.upload_file_outlined, size: 18),
        const SizedBox(width: 8),
        Text(LocaleKeys.import.tr()),
      ],
    ),
  );
}