import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';

/// FeatureCard — matches the SVG design:
/// • Vertical teal gradient border (#67B8AC → #4A857C → #2E524D)
/// • Left pill badge with chevron arrow + label (teal)
/// • Info circle icon (gray)
/// • Expandable text content (supports Arabic/RTL)
/// • 78×78 profile/product image on the right
class FeatureCard extends StatelessWidget {
  /// Text shown inside the left badge (e.g., category, status, service name)
  final String badgeLabel;

  /// Primary title text
  final String title;

  /// Optional subtitle / description
  final String? subtitle;

  /// Image displayed on the right side (raster).
  final ImageProvider? image;

  /// Optional widget to render in the image slot (SVG, Lottie, etc.).
  /// When provided it takes precedence over [image].
  final Widget? imageWidget;

  /// Fired when the card body is tapped
  final VoidCallback? onTap;

  /// Fired when the ℹ️ icon is tapped
  final VoidCallback? onInfoTap;

  const FeatureCard({
    required this.badgeLabel,
    required this.title,
    super.key,
    this.subtitle,
    this.image,
    this.imageWidget,
    this.onTap,
    this.onInfoTap,
  });

  // ── Brand colors (extracted from SVG gradient & fills) ────────────────────
  static const Color _gradTop = Color(0xFF67B8AC);
  static const Color _gradMid = Color(0xFF4A857C);
  static const Color _gradBottom = Color(0xFF2E524D);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: _GradientBorder(
      child: SizedBox(
        height: 103, // inner height after 1px border on each side
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _ProfileImage(image: image, imageWidget: imageWidget),
              Expanded(
                child: _TextSection(title: title, subtitle: subtitle),
              ),
              
              _BadgeChip(label: badgeLabel),
            ],
          ),
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Gradient border container (1 px, top→bottom)
// ─────────────────────────────────────────────────────────────────────────────
class _GradientBorder extends StatelessWidget {
  final Widget child;
  const _GradientBorder({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          FeatureCard._gradTop,
          FeatureCard._gradMid,
          FeatureCard._gradBottom,
        ],
        stops: <double>[0.0, 0.5, 1.0],
      ),
    ),
    padding: const EdgeInsets.all(1),
    child: Container(
      decoration: BoxDecoration(
        color: Theme.of(context).extension<AppColors>()!.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Left pill/badge chip  (78 × 31 px, vertically centered in the card)
// ─────────────────────────────────────────────────────────────────────────────
class _BadgeChip extends StatelessWidget {
  final String label;
  const _BadgeChip({required this.label});

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      Text(
        label,
        style: const TextStyle(
          color: FeatureCard._gradTop,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
      const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 12,
        color: FeatureCard._gradTop,
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Center text section (title + optional subtitle)
// ─────────────────────────────────────────────────────────────────────────────
class _TextSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _TextSection({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = Theme.of(context).extension<AppColors>()!;
    final AppTextStyles textStyles = Theme.of(context).extension<AppTextStyles>()!;
    
    return Column(
      spacing: 3,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: textStyles.subTitle.copyWith(fontSize: 16, color: colors.onSurface),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: textStyles.bodySmall.copyWith(
              color: colors.onSurfaceSecondary,
              fontSize: 11,
              height: 1.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Right profile / product image  (78 × 78 px, rounded corners)
// ─────────────────────────────────────────────────────────────────────────────
class _ProfileImage extends StatelessWidget {
  final ImageProvider? image;
  final Widget? imageWidget;
  const _ProfileImage({this.image, this.imageWidget});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = Theme.of(context).extension<AppColors>()!;
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 78,
        height: 78,
        child: imageWidget != null
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(width: 78, height: 78, child: imageWidget),
              )
            : image != null
            ? Image(image: image!, fit: BoxFit.cover)
            : Container(
                color: colors.surfaceContainer,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: colors.onSurfaceDisabled,
                  size: 40,
                ),
              ),
      ),
    );
  }
}
