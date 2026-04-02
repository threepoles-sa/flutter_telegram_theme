import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/benefit_category.dart';

class CategorizedBenefitsSection extends StatefulWidget {
  final List<BenefitCategory> categories;
  final EdgeInsetsGeometry padding;

  const CategorizedBenefitsSection({
    required this.categories,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    super.key,
  });

  @override
  State<CategorizedBenefitsSection> createState() =>
      _CategorizedBenefitsSectionState();
}

class _CategorizedBenefitsSectionState
    extends State<CategorizedBenefitsSection> {
  static const double _sidebarWidth = 44;
  static const double _barWidth = 20;
  static const double _barRadius = 39;
  static const double _iconSize = 16;
  static const double _iconTopPadding = 8;

  late List<Size?> _sectionSizes;

  @override
  void initState() {
    super.initState();
    _sectionSizes = List<Size?>.filled(widget.categories.length, null);
  }

  @override
  void didUpdateWidget(covariant CategorizedBenefitsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categories.length != widget.categories.length) {
      _sectionSizes = List<Size?>.filled(widget.categories.length, null);
    }
  }

  void _onSectionSized(int index, Size size) {
    final Size? old = _sectionSizes[index];
    if (old == size) {
      return;
    }
    setState(() => _sectionSizes[index] = size);
  }

  bool get _hasAllSizes => _sectionSizes.every((Size? e) => e != null);

  double get _totalHeight => _sectionSizes.fold<double>(
    0,
    (double sum, Size? s) => sum + (s?.height ?? 0),
  );

  double _topForSection(int index) {
    double top = 0;
    for (int i = 0; i < index; i++) {
      top += (_sectionSizes[i]?.height ?? 0);
    }
    return top;
  }

  double _remainingHeightFromSection(int index) {
    double remaining = 0;
    for (int i = index; i < widget.categories.length; i++) {
      remaining += (_sectionSizes[i]?.height ?? 0);
    }
    return remaining;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: widget.padding,
      child: Row(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: _sidebarWidth,
            height: _hasAllSizes ? _totalHeight : 0,
            child: _hasAllSizes
                ? Stack(
                    children: <Widget>[
                      for (int i = 0; i < widget.categories.length; i++)
                        Positioned(
                          left: (_sidebarWidth - _barWidth) / 2,
                          right: (_sidebarWidth - _barWidth) / 2,
                          bottom: 0,
                          height: _remainingHeightFromSection(i),
                          child: Container(
                            decoration: BoxDecoration(
                              color: widget.categories[i].color,
                              borderRadius: BorderRadius.circular(_barRadius),
                            ),
                          ),
                        ),
                      for (int i = 0; i < widget.categories.length; i++)
                        Positioned(
                          top: _topForSection(i) + _iconTopPadding,
                          left: (_sidebarWidth - _iconSize) / 2,
                          width: _iconSize,
                          height: _iconSize,
                          child: widget.categories[i].assetIcon != null
                              ? SvgPicture.asset(
                                  widget.categories[i].assetIcon!,
                                  width: _iconSize,
                                  height: _iconSize,
                                  colorFilter: ColorFilter.mode(
                                    context.appColors.onOnboardingCard,
                                    BlendMode.srcIn,
                                  ),
                                )
                              : Icon(
                                  widget.categories[i].icon,
                                  size: _iconSize,
                                  color: context.appColors.onOnboardingCard,
                                ),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List<Widget>.generate(
                widget.categories.length,
                (int i) => MeasureSize(
                  onChange: (Size s) => _onSectionSized(i, s),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _BenefitSection(category: widget.categories[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitSection extends StatelessWidget {
  final BenefitCategory category;

  const _BenefitSection({required this.category});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        category.title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontSize: 17, color: category.color),
      ),
      const SizedBox(height: 8),
      ...category.benefits.map(
        (String benefit) => Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(benefit),
        ),
      ),
    ],
  );
}

class MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const MeasureSize({required this.onChange, required Widget child, super.key})
    : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MeasureSizeRenderObject(onChange);
}

class _MeasureSizeRenderObject extends RenderProxyBox {
  final ValueChanged<Size> onChange;
  Size? _oldSize;

  _MeasureSizeRenderObject(this.onChange);

  @override
  void performLayout() {
    super.performLayout();
    final Size? newSize = child?.size;
    if (newSize == null || newSize == _oldSize) {
      return;
    }
    _oldSize = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(newSize));
  }
}
