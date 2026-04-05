import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:salon_template/constants/app_constants.dart';

enum InvoiceTemplatePageFormat {
  a4,
  small;

  static InvoiceTemplatePageFormat fromJsonValue(String? value) {
    switch (value) {
      case 'small':
        return InvoiceTemplatePageFormat.small;
      case 'a4':
      default:
        return InvoiceTemplatePageFormat.a4;
    }
  }

  String get jsonValue => switch (this) {
    InvoiceTemplatePageFormat.a4 => 'a4',
    InvoiceTemplatePageFormat.small => 'small',
  };

  PdfPageFormat get pdfPageFormat => switch (this) {
    InvoiceTemplatePageFormat.a4 => PdfPageFormat.a4,
    InvoiceTemplatePageFormat.small => PdfPageFormat.roll80,
  };
}

class InvoiceTemplateSettings extends Equatable {
  const InvoiceTemplateSettings({
    required this.pageFormat,
    required this.language,
    required this.primaryColor,
    this.logoImage,
    this.footerLogoImage,
  });

  factory InvoiceTemplateSettings.fromJson(Map<String, dynamic> json) {
    final String? primaryColorValue = json['primaryColor'] as String?;

    return InvoiceTemplateSettings(
      pageFormat: InvoiceTemplatePageFormat.fromJsonValue(
        json['pageFormat'] as String?,
      ),
      language: json['language'] as String? ?? 'ar',
      primaryColor: _colorFromHex(primaryColorValue) ?? kPrimaryColor,
      logoImage: json['logoImage'] as String?,
      footerLogoImage: json['footerLogoImage'] as String?,
    );
  }

  final InvoiceTemplatePageFormat pageFormat;
  final String language;
  final Color primaryColor;
  final String? logoImage;
  final String? footerLogoImage;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'pageFormat': pageFormat.jsonValue,
    'language': language,
    'primaryColor': _colorToHex(primaryColor),
    if (logoImage != null && logoImage!.isNotEmpty) 'logoImage': logoImage,
    if (footerLogoImage != null && footerLogoImage!.isNotEmpty)
      'footerLogoImage': footerLogoImage,
  };

  InvoiceTemplateSettings copyWith({
    InvoiceTemplatePageFormat? pageFormat,
    String? language,
    Color? primaryColor,
    String? logoImage,
    String? footerLogoImage,
  }) => InvoiceTemplateSettings(
    pageFormat: pageFormat ?? this.pageFormat,
    language: language ?? this.language,
    primaryColor: primaryColor ?? this.primaryColor,
    logoImage: logoImage ?? this.logoImage,
    footerLogoImage: footerLogoImage ?? this.footerLogoImage,
  );

  @override
  List<Object?> get props => <Object?>[
    pageFormat,
    language,
    primaryColor,
    logoImage,
    footerLogoImage,
  ];
}

class InvoiceTemplateNode extends Equatable {
  const InvoiceTemplateNode({
    required this.type,
    this.data = const <String, dynamic>{},
    this.child,
    this.children = const <InvoiceTemplateNode>[],
  });

  factory InvoiceTemplateNode.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> mutableJson = Map<String, dynamic>.from(json);
    final String? type = mutableJson.remove('type') as String?;

    if (type == null || type.isEmpty) {
      throw const FormatException(
        'Invoice template nodes must include a non-empty "type" field.',
      );
    }

    final dynamic childJson = mutableJson.remove('child');
    final dynamic childrenJson = mutableJson.remove('children');

    return InvoiceTemplateNode(
      type: type,
      data: mutableJson,
      child: childJson is Map<String, dynamic>
          ? InvoiceTemplateNode.fromJson(childJson)
          : childJson is Map
          ? InvoiceTemplateNode.fromJson(Map<String, dynamic>.from(childJson))
          : null,
      children: childrenJson is List<dynamic>
          ? childrenJson
                .whereType<Map>()
                .map(
                  (Map<dynamic, dynamic> item) => InvoiceTemplateNode.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const <InvoiceTemplateNode>[],
    );
  }

  final String type;
  final Map<String, dynamic> data;
  final InvoiceTemplateNode? child;
  final List<InvoiceTemplateNode> children;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    ...data,
    if (child != null) 'child': child!.toJson(),
    if (children.isNotEmpty)
      'children': children
          .map((InvoiceTemplateNode item) => item.toJson())
          .toList(),
  };

  @override
  List<Object?> get props => <Object?>[type, data, child, children];
}

class InvoiceTemplate extends Equatable {
  const InvoiceTemplate({
    required this.settings,
    this.id,
    this.name,
    this.header = const <InvoiceTemplateNode>[],
    this.content = const <InvoiceTemplateNode>[],
    this.footer = const <InvoiceTemplateNode>[],
  });

  factory InvoiceTemplate.a4({
    String? id,
    String? name,
    InvoiceTemplateSettings? settings,
    List<InvoiceTemplateNode> header = const <InvoiceTemplateNode>[],
    List<InvoiceTemplateNode> content = const <InvoiceTemplateNode>[],
    List<InvoiceTemplateNode> footer = const <InvoiceTemplateNode>[],
  }) => InvoiceTemplate(
    id: id,
    name: name,
    settings:
        (settings ??
                const InvoiceTemplateSettings(
                  pageFormat: InvoiceTemplatePageFormat.a4,
                  language: 'ar',
                  primaryColor: kPrimaryColor,
                ))
            .copyWith(pageFormat: InvoiceTemplatePageFormat.a4),
    header: header,
    content: content,
    footer: footer,
  );

  factory InvoiceTemplate.small({
    String? id,
    String? name,
    InvoiceTemplateSettings? settings,
    List<InvoiceTemplateNode> header = const <InvoiceTemplateNode>[],
    List<InvoiceTemplateNode> content = const <InvoiceTemplateNode>[],
    List<InvoiceTemplateNode> footer = const <InvoiceTemplateNode>[],
  }) => InvoiceTemplate(
    id: id,
    name: name,
    settings:
        (settings ??
                const InvoiceTemplateSettings(
                  pageFormat: InvoiceTemplatePageFormat.small,
                  language: 'ar',
                  primaryColor: kPrimaryColor,
                ))
            .copyWith(pageFormat: InvoiceTemplatePageFormat.small),
    header: header,
    content: content,
    footer: footer,
  );

  factory InvoiceTemplate.fromJson(Map<String, dynamic> json) {
    final InvoiceTemplateSettings settings = InvoiceTemplateSettings.fromJson(
      Map<String, dynamic>.from(
        json['settings'] as Map? ?? const <String, dynamic>{},
      ),
    );

    return InvoiceTemplate(
      id: json['id'] as String?,
      name: json['name'] as String?,
      settings: settings,
      header: _nodesFromJson(json['header']),
      content: _nodesFromJson(json['content']),
      footer: _nodesFromJson(json['footer']),
    );
  }

  final String? id;
  final String? name;
  final InvoiceTemplateSettings settings;
  final List<InvoiceTemplateNode> header;
  final List<InvoiceTemplateNode> content;
  final List<InvoiceTemplateNode> footer;

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (id != null && id!.isNotEmpty) 'id': id,
    if (name != null && name!.isNotEmpty) 'name': name,
    'settings': settings.toJson(),
    'header': header.map((InvoiceTemplateNode item) => item.toJson()).toList(),
    'content': content
        .map((InvoiceTemplateNode item) => item.toJson())
        .toList(),
    'footer': footer.map((InvoiceTemplateNode item) => item.toJson()).toList(),
  };

  InvoiceTemplate copyWith({
    String? id,
    String? name,
    InvoiceTemplateSettings? settings,
    List<InvoiceTemplateNode>? header,
    List<InvoiceTemplateNode>? content,
    List<InvoiceTemplateNode>? footer,
  }) => InvoiceTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    settings: settings ?? this.settings,
    header: header ?? this.header,
    content: content ?? this.content,
    footer: footer ?? this.footer,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    settings,
    header,
    content,
    footer,
  ];

  static List<InvoiceTemplateNode> _nodesFromJson(dynamic rawValue) {
    if (rawValue is! List<dynamic>) {
      return const <InvoiceTemplateNode>[];
    }

    return rawValue
        .whereType<Map>()
        .map(
          (Map<dynamic, dynamic> item) =>
              InvoiceTemplateNode.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
  }
}

Color? _colorFromHex(String? hex) {
  if (hex == null || hex.isEmpty) {
    return null;
  }

  final String normalized = hex.replaceFirst('#', '');
  final String argb = normalized.length == 6 ? 'FF$normalized' : normalized;
  if (argb.length != 8) {
    return null;
  }

  return Color(int.parse(argb, radix: 16));
}

String _colorToHex(Color color) {
  final String hex = color.toARGB32().toRadixString(16).toUpperCase();
  return '#${hex.substring(2)}';
}
