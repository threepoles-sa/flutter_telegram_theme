import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:url_launcher/url_launcher.dart';

/// Displays the promotional media (TikTok) section on the campaign page.
///
/// When no video URL is available, tapping the card triggers [onRequest] so
/// the parent can open the promo-video request sheet.
class CampaignPromoMediaCard extends StatelessWidget {
  const CampaignPromoMediaCard({super.key, required this.onRequest});

  /// Callback invoked (optionally wrapped with premium checks by the parent)
  /// when the user taps the card to request a promo video.
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;

    return BlocBuilder<CampaignCubit, CampaignState>(
      buildWhen: (CampaignState prev, CampaignState curr) =>
          prev.mediaRequest != curr.mediaRequest ||
          prev.mediaRequestStatus != curr.mediaRequestStatus ||
          prev.thumbnail != curr.thumbnail ||
          prev.thumbnailStatus != curr.thumbnailStatus,
      builder: (BuildContext context, CampaignState state) {
        final CampaignMediaRequest? mediaRequest = state.mediaRequest;
        final String? mediaUrl = mediaRequest?.mediaUrl;
        final bool isAbleToRequest =
            mediaRequest == null ||
            mediaRequest.status == null ||
            mediaRequest.status == CampaignMediaRequestStatus.unknown;

        logger.i('Media request status: $mediaRequest, media URL: $mediaUrl');

        return mediaUrl.isBlank
            ? InkWell(
                onTap: isAbleToRequest ? onRequest : null,
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: kDefaultRadius, side: BorderSide(color: colorScheme.outline)),
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 16,
                      children: <Widget>[
                        SvgPicture.asset(
                          AppStrings.tiktokLogoIcon,
                          width: 34,
                          height: 34,
                        ),
                        Expanded(
                          child: Text(
                            LocaleKeys.campaign_your_promo_clip.tr(),
                            style: textTheme.bodyLarge,
                            softWrap: true,
                          ),
                        ),
                        Text(
                          isAbleToRequest
                              ? LocaleKeys.campaign_create_request.tr()
                              : LocaleKeys.campaign_request_pending.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.tertiary,
                          ),
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : InkWell(
                onTap: () async {
                  try {
                    await launchUrl(
                      Uri.parse(mediaUrl ?? ''),
                      mode: LaunchMode.externalApplication,
                    );
                  } catch (_) {}
                },
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 16,
                      children: <Widget>[
                        // Thumbnail with TikTok icon overlay
                        BlocSelector<CampaignCubit, CampaignState, XFile?>(
                          selector: (CampaignState s) => s.thumbnail,
                          builder: (BuildContext ctx, XFile? thumbFile) {
                            if (thumbFile != null) {
                              final String p = thumbFile.path;
                              Widget imageWidget;
                              if (p.startsWith('http')) {
                                imageWidget = CachedNetworkImage(
                                  imageUrl: p,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  placeholder:
                                      (BuildContext context, String url) =>
                                          const SizedBox(
                                            width: 64,
                                            height: 64,
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                  errorWidget:
                                      (
                                        BuildContext context,
                                        String url,
                                        Object error,
                                      ) => const Icon(Icons.error, size: 64),
                                );
                              } else {
                                imageWidget = Image.file(
                                  File(p),
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                );
                              }
                              return Stack(
                                children: <Widget>[
                                  Opacity(
                                    opacity: 0.8,
                                    child: ClipRRect(
                                      borderRadius: kDefaultRadius,
                                      child: imageWidget,
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: Align(
                                      alignment: Alignment.center,
                                      child: SvgPicture.asset(
                                        AppStrings.tiktokLogoIcon,
                                        width: 24,
                                        height: 24,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            return const Skeletonizer(
                              enabled: true,
                              child: Skeleton.shade(
                                child: SizedBox(width: 64, height: 64),
                              ),
                            );
                          },
                        ),

                        // Title & subtitle
                        Expanded(
                          child: Column(
                            spacing: 2,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '${LocaleKeys.campaign_promo_video.tr()} 🎉',
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                softWrap: true,
                              ),
                              Text(
                                LocaleKeys.campaign_watch_on_tiktok.tr(),
                                style: textTheme.bodyMedium,
                                softWrap: true,
                              ),
                            ],
                          ),
                        ),

                        // Arrow icon (diagonal)
                        Container(
                          padding: const EdgeInsets.all(2),
                          transform: Matrix4.rotationZ(
                            (context.isRtl ? 1 : -1) * math.pi / 4,
                          ),
                          transformAlignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colorScheme.tertiary,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_forward,
                            size: 18,
                            color: colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
      },
    );
  }
}
