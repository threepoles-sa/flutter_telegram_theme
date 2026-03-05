import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:convert';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:http/http.dart' as http;
import 'package:metadata_fetch/metadata_fetch.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:cross_file/cross_file.dart';

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb; // for platform detection

part 'campaign_state.dart';

class CampaignCubit extends Cubit<CampaignState> {
  final CampaignRepository _repository;
  final ReportRepository _reportRepository;
  Timer? _timer;

  CampaignCubit(this._repository, this._reportRepository)
    : super(const CampaignState());

  Future<void> loadProfile() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .getProfile();
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile profile) => _setProfileAndStartTimer(
        status: RequestStatus.success,
        profile: profile,
      ),
    );
    // fire stats load regardless
    unawaited(loadStats());
    // fire available campaigns load regardless
    unawaited(loadAvailableCampaigns());
  }

  /// track the currently chosen campaign category id (nullable)
  void selectCategory(String? categoryId) {
    emit(state.copyWith(selectedCategoryId: categoryId));
  }

  /// Cancel (disable) the campaign.
  /// Returns either an [ApiException] on failure or the updated profile on success.
  Future<Either<ApiException, CampaignProfile>> cancelCampaign() async {
    if (state.profile == null) {
      // nothing to cancel; treat as success with existing profile
      return Right<ApiException, CampaignProfile>(state.profile!);
    }
    emit(state.copyWith(cancelStatus: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .cancelCampaign(state.profile?.campaignSalonId ?? '');
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          cancelStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        cancelStatus: RequestStatus.success,
        profile: updated,
      ),
    );
    return result;
  }

  /// Change campaign type
  Future<void> changeCampaignCategory(String categoryId) async {
    if (state.profile == null) return;
    emit(state.copyWith(changeTypeStatus: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .changeCampaignCategory(categoryId);
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          changeTypeStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        changeTypeStatus: RequestStatus.success,
        profile: updated,
      ),
    );
  }

  /// Subscribe to campaign (enable and set category)
  Future<void> subscribeCampaign(String categoryId) async {
    // we reuse status for subscription toggles
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .changeCampaignCategory(categoryId);
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignProfile updated) => _setProfileAndStartTimer(
        status: RequestStatus.success,
        profile: updated,
      ),
    );
  }

  void _setProfileAndStartTimer({
    RequestStatus? status,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
    required CampaignProfile profile,
  }) {
    // cancel existing timer
    _timer?.cancel();

    // emit initial state with profile (include promotional URL)
    emit(
      state.copyWith(
        status: status ?? state.status,
        cancelStatus: cancelStatus ?? state.cancelStatus,
        changeTypeStatus: changeTypeStatus ?? state.changeTypeStatus,
        profile: profile,
        selectedCategoryId: profile.selectedCategory?.id,
        promotionalUrl: Features.campaignPromotionalUrl(),
      ),
    );

    // try loading thumbnail if url present and platform allows
    final String? url = Features.campaignPromotionalUrl();
    if (url != null && !kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      loadThumbnail(url);
    }

    // start countdown if remainingTime > 0
    if (profile.remainingTime.inSeconds > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final CampaignProfile? current = state.profile;
        if (current == null) {
          _timer?.cancel();
          return;
        }

        final Duration newRemaining =
            current.remainingTime - const Duration(seconds: 1);

        if (newRemaining.inSeconds <= 0) {
          // final update to zero and stop timer
          final CampaignProfile updated = current.copyWith(
            remainingTime: Duration.zero,
          );
          emit(state.copyWith(profile: updated));
          _timer?.cancel();
        } else {
          final CampaignProfile updated = current.copyWith(
            remainingTime: newRemaining,
          );
          emit(state.copyWith(profile: updated));
        }
      });
    }
  }

  Future<void> loadStats() async {
    emit(state.copyWith(statsStatus: RequestStatus.loading));
    final Either<ApiException, CampaignStats> result = await _reportRepository
        .getCampaignStats();
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          statsStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (CampaignStats stats) => emit(
        state.copyWith(statsStatus: RequestStatus.success, stats: stats),
      ),
    );
  }

  /// fetch all campaigns the salon can choose from
  Future<void> loadAvailableCampaigns() async {
    emit(state.copyWith(availableStatus: RequestStatus.loading));
    final Either<ApiException, List<AvailableCampaign>> result =
        await _repository.getAvailableCampaigns();
    result.fold(
      (ApiException e) => emit(
        state.copyWith(
          availableStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      ),
      (List<AvailableCampaign> list) => emit(
        state.copyWith(
          availableStatus: RequestStatus.success,
          availableCampaigns: list,
        ),
      ),
    );
  }

  /// Attempts to fetch a thumbnail image for the given URL using a
  /// sequence of heuristics: oEmbed (TikTok/YouTube), direct video frame
  /// extraction, and finally Open Graph metadata.  Returns a URL string or
  /// local file path; null if nothing could be obtained.
  static Future<String?> fetchThumbnail(String url) async {
    // 1. oEmbed for TikTok / YouTube
    if (url.contains('tiktok.com') ||
        url.contains('youtube.com') ||
        url.contains('youtu.be')) {
      final endpoint = url.contains('tiktok.com')
          ? 'https://www.tiktok.com/oembed'
          : 'https://www.youtube.com/oembed';
      try {
        final response = await http.get(
          Uri.parse('$endpoint?url=${Uri.encodeComponent(url)}'),
        );
        if (response.statusCode == 200) {
          return json.decode(response.body)['thumbnail_url'] as String?;
        }
      } catch (_) {}
    }

    // 2. Direct Video File Extraction (only supported on mobile)
    if (url.endsWith('.mp4') || url.endsWith('.mov') || url.endsWith('.mkv')) {
      try {
        final tempDir = await getTemporaryDirectory();
        final XFile? file = await VideoThumbnail.thumbnailFile(
          video: url,
          thumbnailPath: tempDir.path,
          imageFormat: ImageFormat.WEBP,
          maxHeight: 200,
          quality: 75,
        );
        return file?.path; // local path string
      } catch (_) {}
    }

    // 3. Open Graph Metadata (fallback for Vimeo, Instagram, etc.)
    try {
      var data = await MetadataFetch.extract(url);
      return data?.image;
    } catch (_) {}
    return null;
  }

  Future<void> loadThumbnail(String url) async {
    // video_thumbnail only has mobile implementations; skip elsewhere
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      logger.w('Thumbnail generation not supported on this platform');
      emit(state.copyWith(thumbnailStatus: RequestStatus.failure));
      return;
    }

    emit(state.copyWith(thumbnailStatus: RequestStatus.loading));
    try {
      final String? thumb = await fetchThumbnail(url);
      if (thumb != null) {
        emit(
          state.copyWith(
            thumbnailStatus: RequestStatus.success,
            thumbnail: XFile(thumb),
          ),
        );
      } else {
        emit(state.copyWith(thumbnailStatus: RequestStatus.failure));
      }
    } catch (e, s) {
      logger.e('Error generating thumbnail', error: e, stackTrace: s);
      emit(
        state.copyWith(
          thumbnailStatus: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
