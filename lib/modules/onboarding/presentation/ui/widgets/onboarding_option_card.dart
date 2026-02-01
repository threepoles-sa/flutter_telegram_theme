import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';

class OnboardingOptionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? imageUrl;
  final bool selected;
  final VoidCallback onTap;
  final bool dense;

  const OnboardingOptionCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
    this.subtitle,
    this.imageUrl,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color overlay = selected
        ? kPrimaryColor.withOpacity(0.18)
        : OnboardingStyles.cardColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: overlay,
        borderRadius: OnboardingStyles.cardRadius,
        border: Border.all(
          color: selected ? kPrimaryColor : OnboardingStyles.cardStroke,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: OnboardingStyles.cardRadius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(dense ? 12 : 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 44,
                height: 44,
                child: imageUrl != null && imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl!,
                        imageBuilder:
                            (
                              BuildContext context,
                              ImageProvider<Object> imageProvider,
                            ) => Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: DecorationImage(
                                  image: imageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                        placeholder: (BuildContext context, String url) =>
                            _buildIcon(context),
                        errorWidget:
                            (BuildContext context, String url, Object error) =>
                                _buildIcon(context),
                      )
                    : _buildIcon(context),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: subtitle == null || subtitle!.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: const TextStyle(
                              color: OnboardingStyles.primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            title,
                            style: const TextStyle(
                              color: OnboardingStyles.primaryText,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle!,
                            style: const TextStyle(
                              color: OnboardingStyles.tertiaryText,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: selected ? kPrimaryColor.withOpacity(0.22) : Colors.white12,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(
      icon,
      size: 24,
      color: selected ? kPrimaryColor : Colors.white70,
    ),
  );
}
