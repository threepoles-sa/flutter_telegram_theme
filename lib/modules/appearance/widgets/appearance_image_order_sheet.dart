import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reorderables/reorderables.dart' as reorder;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

/// Represents a single item in the reorderable list, wrapping either
/// an existing [SalonAttribute] or a pending [PlatformFile].
class _OrderItem {
  _OrderItem.existing(SalonAttribute attr) : attribute = attr, file = null;

  _OrderItem.pending(PlatformFile f) : attribute = null, file = f;

  final SalonAttribute? attribute;
  final PlatformFile? file;

  bool get isExisting => attribute != null;

  String get displayName {
    if (isExisting) {
      final String url = attribute!.attributeValue;
      final String segment =
          Uri.tryParse(url)?.pathSegments.lastOrNull ?? 'image';
      // Trim to 20 chars for readability
      return segment.length > 20
          ? '...${segment.substring(segment.length - 20)}'
          : segment;
    }
    return file?.name ?? '';
  }

  ImageProvider? get imageProvider {
    if (isExisting) {
      final String url = attribute!.attributeValue;
      if (url.isNotEmpty) {
        return CachedNetworkImageProvider(url);
      }
    } else if (file != null) {
      if (kIsWeb && file!.bytes != null) {
        return MemoryImage(file!.bytes!);
      } else if (file!.path != null) {
        return FileImage(File(file!.path!));
      }
    }
    return null;
  }
}

/// Bottom sheet for reordering gallery images via drag-and-drop.
class AppearanceImageOrderSheet {
  const AppearanceImageOrderSheet._();

  /// Shows the reorder sheet via [CustomBottomSheet].
  static void show(
    BuildContext context, {
    required List<SalonAttribute> existingImages,
    required List<PlatformFile> pendingImages,
  }) {
    final AppearanceCubit cubit = context.read<AppearanceCubit>();

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.gallery_order_images.tr(),
      height: 800,
      widget: (BuildContext sheetContext) => _OrderSheetContent(
        existingImages: existingImages,
        pendingImages: pendingImages,
        cubit: cubit,
        sheetContext: sheetContext,
      ),
    );
  }
}

class _OrderSheetContent extends StatefulWidget {
  const _OrderSheetContent({
    required this.existingImages,
    required this.pendingImages,
    required this.cubit,
    required this.sheetContext,
  });

  final List<SalonAttribute> existingImages;
  final List<PlatformFile> pendingImages;
  final AppearanceCubit cubit;
  final BuildContext sheetContext;

  @override
  State<_OrderSheetContent> createState() => _OrderSheetContentState();
}

class _OrderSheetContentState extends State<_OrderSheetContent> {
  late final List<_OrderItem> _items;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _items = <_OrderItem>[
      for (final SalonAttribute attr in widget.existingImages)
        _OrderItem.existing(attr),
      for (final PlatformFile f in widget.pendingImages) _OrderItem.pending(f),
    ];
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      final _OrderItem item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _save() {
    final List<SalonAttribute> reorderedExisting = <SalonAttribute>[];
    final List<PlatformFile> reorderedPending = <PlatformFile>[];

    for (final _OrderItem item in _items) {
      if (item.isExisting) {
        reorderedExisting.add(item.attribute!);
      } else {
        reorderedPending.add(item.file!);
      }
    }

    widget.cubit.reorderGalleryImages(
      reorderedExisting: reorderedExisting,
      reorderedPending: reorderedPending,
    );
    Navigator.of(widget.sheetContext).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Expanded(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: <Widget>[
            reorder.ReorderableSliverList(
              delegate: reorder.ReorderableSliverChildListDelegate(<Widget>[
                for (int i = 0; i < _items.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 8,
                    ),
                    child: _OrderListTile(
                      key: ValueKey<String>(
                        _items[i].isExisting
                            ? 'existing_${_items[i].attribute!.id}'
                            : 'pending_${_items[i].file!.name}_$i',
                      ),
                      item: _items[i],
                      index: i,
                      onRemove: () => _removeItem(i),
                    ),
                  ),
              ]),
              onReorder: _onReorder,
              buildDraggableFeedback:
                  (
                    BuildContext context,
                    BoxConstraints constraints,
                    Widget child,
                  ) {
                    // The framework may wrap our Padding in IndexedSemantics or other widgets.
                    // We safely unwrap to find the inner _OrderListTile for clean feedback.
                    Widget inner = child;
                    while (inner is IndexedSemantics || inner is Padding) {
                      if (inner is IndexedSemantics) {
                        inner = inner.child ?? inner;
                      } else if (inner is Padding) {
                        inner = inner.child ?? inner;
                      } else {
                        break;
                      }

                      if (inner == child) {
                        break;
                      }
                    }

                    return ConstrainedBox(
                      constraints: constraints,
                      child: Material(
                        color: kTransparent,
                        elevation: 0,
                        child: inner,
                      ),
                    );
                  },
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _save,
            child: Text(LocaleKeys.save.tr()),
          ),
        ),
      ),
    ],
  );
}

class _OrderListTile extends StatelessWidget {
  const _OrderListTile({
    required super.key,
    required this.item,
    required this.index,
    required this.onRemove,
  });

  final _OrderItem item;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final ImageProvider? provider = item.imageProvider;

    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appColors.cardBorderSubtle),
      ),
      child: Row(
        children: <Widget>[
          // Drag handle — instant drag via ReorderableDragStartListener
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.drag_indicator,
                color: appColors.onSurfaceVariant,
                size: 30,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Filename
          Expanded(
            child: Text(
              item.displayName,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8),

          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 60,
              height: 60,
              child: provider != null
                  ? Image(image: provider, fit: BoxFit.cover)
                  : Container(
                      color: appColors.outline,
                      child: Icon(
                        Icons.image,
                        size: 30,
                        color: appColors.onSurfaceVariant,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),

          // Close button
          GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: appColors.successIndicatorContainer,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: appColors.onSurface),
              ),
              child: Icon(Icons.close, size: 16, color: appColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
