import 'package:flutter/material.dart';

class TermsSection {
  final String titleAr;
  final String titleEn;
  final String contentAr;
  final String contentEn;
  final IconData icon;

  const TermsSection({
    required this.titleAr,
    required this.titleEn,
    required this.contentAr,
    required this.contentEn,
    required this.icon,
  });

  String getTitle(String locale) => locale.startsWith('ar') ? titleAr : titleEn;

  String getContent(String locale) =>
      locale.startsWith('ar') ? contentAr : contentEn;

  factory TermsSection.fromJson(Map<String, dynamic> json) => TermsSection(
        titleAr: json['title_ar'] ?? '',
        titleEn: json['title_en'] ?? '',
        contentAr: json['content_ar'] ?? '',
        contentEn: json['content_en'] ?? '',
        icon: _getIconFromString(json['icon'] ?? 'info'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title_ar': titleAr,
        'title_en': titleEn,
        'content_ar': contentAr,
        'content_en': contentEn,
        'icon': icon.codePoint.toString(),
      };

  static IconData _getIconFromString(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'info':
        return Icons.info_outline;
      case 'collection':
        return Icons.data_usage;
      case 'usage':
        return Icons.settings_applications;
      case 'share':
        return Icons.share;
      case 'security':
        return Icons.security;
      case 'storage':
        return Icons.storage;
      case 'rights':
        return Icons.person_outline;
      case 'children':
        return Icons.child_care;
      case 'cookies':
        return Icons.cookie;
      case 'transfer':
        return Icons.public;
      case 'incidents':
        return Icons.warning_amber_outlined;
      case 'updates':
        return Icons.update;
      case 'contact':
        return Icons.contact_mail;
      default:
        return Icons.info_outline;
    }
  }
}
