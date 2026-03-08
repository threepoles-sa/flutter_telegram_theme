import 'dart:async';
import 'dart:convert';
import 'dart:io' show Directory, Platform;

import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // for platform detection
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:http/http.dart' as http;
import 'package:metadata_fetch/metadata_fetch.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:sharik_app_core/data/extensions/organization_list_extension.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/global.dart';

part 'campaign_state.dart';

class CampaignCubit extends Cubit<CampaignState> {
  final CampaignRepository _repository;
  final ReportRepository _reportRepository;
  final ServicesRepository _servicesRepository;
  final SalonRepository _salonRepository;
  final UserSettingsCubit _userSettingsCubit;
  Timer? _timer;

  CampaignCubit(
    this._repository,
    this._reportRepository,
    this._servicesRepository,
    this._salonRepository,
    this._userSettingsCubit,
  ) : super(const CampaignState());

  /// Load profile; returns error message on failure.
  Future<String?> loadProfile() async {
    emit(state.copyWith(status: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .getProfile();
    String? error;
    result.fold(
      (ApiException e) {
        error = e.message.toString();
        emit(
          state.copyWith(status: RequestStatus.failure, errorMessage: error),
        );
      },
      (CampaignProfile profile) {
        _setProfileAndStartTimer(
          status: RequestStatus.success,
          profile: profile,
        );
        loadStats();
      },
    );
    return error;
  }

  /// Reload all data and return any error messages (null entries indicate success).
  Future<List<String?>> reloadModule() async => Future.wait(<Future<String?>>[
    loadProfile(),
    loadAvailableCampaigns(),
    loadMediaRequest(),
    loadHighlightOptions(),
    loadOrganizationBranchCampaigns(),
  ]);

  Future<String?> loadOrganizationBranchCampaigns() async {
    emit(
      state.copyWith(
        organizationBranchesStatus: RequestStatus.loading,
        organizationBranchesErrorMessage: null,
        organizationBranches: const <CampaignOrganizationBranch>[],
      ),
    );

    final AppServices appServices = GetIt.I<AppServices>();
    final String currentSalonId = appServices.salon?.id ?? '';
    final String? currentOrganizationId = appServices.salon?.organizationId;

    if (currentSalonId.isEmpty) {
      emit(
        state.copyWith(
          organizationBranchesStatus: RequestStatus.success,
          organizationBranches: const <CampaignOrganizationBranch>[],
        ),
      );
      return null;
    }

    final Either<ApiException, List<Organization>> organizationsResult =
        await _salonRepository.getOrganizations();

    String? error;
    await organizationsResult.fold(
      (ApiException e) async {
        error = e.message.toString();
        emit(
          state.copyWith(
            organizationBranchesStatus: RequestStatus.failure,
            organizationBranchesErrorMessage: error,
          ),
        );
      },
      (List<Organization> organizations) async {
        final Organization? currentOrganization =
            organizations.firstWhereOrNull(
              (Organization organization) =>
                  organization.id == currentOrganizationId,
            ) ??
            organizations.activeOrganization(currentSalonId);

        final List<Salon> branches =
            currentOrganization?.salons
                .where((Salon salon) => (salon.id ?? '').isNotEmpty)
                .toList() ??
            <Salon>[];

        if (branches.isEmpty) {
          emit(
            state.copyWith(
              organizationBranchesStatus: RequestStatus.success,
              organizationBranches: const <CampaignOrganizationBranch>[],
            ),
          );
          return;
        }

        List<CampaignOrganizationBranch> entries = branches
            .map(
              (Salon salon) => CampaignOrganizationBranch(
                salon: salon,
                fetchStatus: RequestStatus.loading,
              ),
            )
            .toList();

        emit(state.copyWith(organizationBranches: entries));

        String? firstBranchError;
        for (final Salon salon in branches) {
          final Either<ApiException, CampaignProfile> profileResult =
              await _repository.getProfile(salonId: salon.id);

          if (isClosed) {
            return;
          }

          profileResult.fold(
            (ApiException e) {
              final bool hasNoCampaignProfile = e.statusNumber == 404;
              if (!hasNoCampaignProfile) {
                firstBranchError ??= e.message.toString();
              }

              entries = _replaceOrganizationBranch(
                entries,
                CampaignOrganizationBranch(
                  salon: salon,
                  fetchStatus: hasNoCampaignProfile
                      ? RequestStatus.success
                      : RequestStatus.failure,
                  errorMessage: hasNoCampaignProfile ? null : e.message,
                ),
              );
            },
            (CampaignProfile profile) {
              entries = _replaceOrganizationBranch(
                entries,
                CampaignOrganizationBranch(
                  salon: salon,
                  profile: profile,
                  fetchStatus: RequestStatus.success,
                ),
              );
            },
          );

          emit(state.copyWith(organizationBranches: entries));
        }

        emit(
          state.copyWith(
            organizationBranchesStatus: RequestStatus.success,
            organizationBranches: entries,
            organizationBranchesErrorMessage: firstBranchError,
          ),
        );
      },
    );

    return error;
  }

  List<CampaignOrganizationBranch> _replaceOrganizationBranch(
    List<CampaignOrganizationBranch> entries,
    CampaignOrganizationBranch updated,
  ) => entries
      .map(
        (CampaignOrganizationBranch entry) =>
            entry.salon.id == updated.salon.id ? updated : entry,
      )
      .toList();

  Future<String?> loadHighlightOptions() async {
    emit(
      state.copyWith(
        highlightsStatus: RequestStatus.loading,
        highlightsErrorMessage: null,
      ),
    );

    final List<Service> services = <Service>[];
    final List<ServicesPackage> packages = <ServicesPackage>[];
    String? error;

    final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
      _servicesRepository.getAllServices(
        userPreferences: _userSettingsCubit.state.userPreferences,
        onlyActive: true,
      ),
      _servicesRepository.getAllServicesPackages(
        userPreferences: _userSettingsCubit.state.userPreferences,
        onlyActive: true,
      ),
    ]);

    final Either<ApiException, List<Service>> servicesResult =
        results[0] as Either<ApiException, List<Service>>;
    final Either<ApiException, List<ServicesPackage>> packagesResult =
        results[1] as Either<ApiException, List<ServicesPackage>>;

    servicesResult.fold(
      (ApiException e) {
        error ??= e.message.toString();
      },
      (List<Service> value) {
        services.addAll(value);
      },
    );

    packagesResult.fold(
      (ApiException e) {
        error ??= e.message.toString();
      },
      (List<ServicesPackage> value) {
        packages.addAll(value);
      },
    );

    emit(
      state.copyWith(
        availableServices: services,
        availableServicesPackages: packages,
        highlightsStatus: error == null
            ? RequestStatus.success
            : RequestStatus.failure,
        highlightsErrorMessage: error,
      ),
    );

    return error;
  }

  /// track the currently chosen campaign category id (nullable)
  void selectCategory(String? categoryId) {
    emit(state.copyWith(selectedCategoryId: categoryId));
  }

  /// Clears the [requiresLocationSetup] flag after the view has handled it.
  void clearRequiresLocationSetup() {
    emit(state.copyWith(requiresLocationSetup: false));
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
  /// Change campaign type.  Returns error message on failure, null on success.
  Future<String?> changeCampaignCategory(String categoryId) async {
    emit(state.copyWith(changeTypeStatus: RequestStatus.loading));
    final Either<ApiException, CampaignProfile> result = await _repository
        .changeCampaignCategory(categoryId);
    String? error;
    result.fold(
      (ApiException e) {
        error = e.message.toString();
        emit(
          state.copyWith(
            changeTypeStatus: RequestStatus.failure,
            errorMessage: error,
          ),
        );
      },
      (CampaignProfile updated) {
        _setProfileAndStartTimer(
          changeTypeStatus: RequestStatus.success,
          profile: updated,
        );
      },
    );
    return error;
  }

  /// Subscribe to campaign (enable and set category)
  /// returns error message on failure, or null on success.
  /// Emits [requiresLocationSetup] = true when the API responds with 409
  /// (no location registered), so the view can guide the user to set location.
  /// Subscribe to the currently active campaign, selecting the provided
  /// category.  The underlying API requires both the campaign and category
  /// ids, so the cubit resolves the campaign id from its stored
  /// [availableCampaigns] list; the view doesn't need to know about that.
  ///
  /// Returns an error message on failure, or null on success.  If the API
  /// responds with 409 the state will emit [requiresLocationSetup]=true.
  Future<String?> subscribeCampaign(
    String categoryId, {
    String? salonID,
    String? cityId,
    String? districtId,
  }) async {
    emit(
      state.copyWith(
        status: RequestStatus.loading,
        errorMessage: null,
        requiresLocationSetup: false,
        subscribingSalonId: salonID,
      ),
    );

    // Determine campaign id from available campaigns in state.  Use empty
    // string if none are present; API will treat that as an error if it
    // truly matters.
    String campaignId = state.availableCampaigns?.firstOrNull?.id ?? '';

    if (campaignId.isEmpty) {
      // Reload available campaigns to ensure we have the latest data; maybe one has
      // become available since last load.  If it still comes back empty, then
      await loadAvailableCampaigns();

      if (state.availableCampaigns == null ||
          state.availableCampaigns!.isEmpty) {
        final String error = LocaleKeys.campaign_no_campaigns_available.tr();
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            errorMessage: error,
            clearSubscribingSalonId: true,
          ),
        );
        return error;
      } else {
        // Successfully loaded campaigns, so try to find campaign id again
        campaignId = state.availableCampaigns!.firstOrNull?.id ?? '';

        if (campaignId.isEmpty) {
          final String error = LocaleKeys.campaign_no_campaigns_available.tr();
          emit(
            state.copyWith(
              status: RequestStatus.failure,
              errorMessage: error,
              clearSubscribingSalonId: true,
            ),
          );
          return error;
        }
      }
    }

    final Either<ApiException, CampaignProfile> result = await _repository
        .subscribeToCategory(
          campaignId: campaignId,
          categoryId: categoryId,
          salonId: salonID,
          cityId: cityId,
          districtId: districtId,
        );
    String? error;
    result.fold(
      (ApiException e) {
        if (e.statusNumber == 409) {
          emit(
            state.copyWith(
              status: RequestStatus.failure,
              requiresLocationSetup: true,
              clearSubscribingSalonId: true,
            ),
          );
        } else {
          error = e.message.toString();
          emit(
            state.copyWith(
              status: RequestStatus.failure,
              errorMessage: error,
              requiresLocationSetup: false,
              clearSubscribingSalonId: true,
            ),
          );
        }
      },
      (CampaignProfile _) async {
        await reloadModule();
        if (!isClosed) {
          emit(
            state.copyWith(
              status: RequestStatus.success,
              requiresLocationSetup: false,
              clearSubscribingSalonId: true,
            ),
          );
        }
      },
    );
    return error;
  }

  void _setProfileAndStartTimer({
    required CampaignProfile profile,
    RequestStatus? status,
    RequestStatus? cancelStatus,
    RequestStatus? changeTypeStatus,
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
        requiresLocationSetup: false,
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

  /// Fetch the existing promotional media request for the enrolled campaign.
  Future<String?> loadMediaRequest() async {
    emit(state.copyWith(mediaRequestStatus: RequestStatus.loading));
    final Either<ApiException, CampaignMediaRequest?> result = await _repository
        .getMediaRequest();
    String? error;
    result.fold(
      (ApiException e) {
        error = e.message.toString();
        emit(
          state.copyWith(
            mediaRequestStatus: RequestStatus.failure,
            errorMessage: error,
          ),
        );
      },
      (CampaignMediaRequest? req) {
        emit(
          state.copyWith(
            mediaRequest: req,
            clearMediaRequest: req == null,
            mediaRequestStatus: RequestStatus.success,
          ),
        );
        // If the media request has a URL, load thumbnail for it
        final String? mediaUrl = req?.mediaUrl;
        if (mediaUrl != null &&
            !kIsWeb &&
            (Platform.isAndroid || Platform.isIOS)) {
          loadThumbnail(mediaUrl);
        }
      },
    );
    return error;
  }

  /// Submit a new promotional media request with the provided note.
  Future<String?> submitMediaRequest(
    String note, {
    List<Service> services = const <Service>[],
    String? dialCode,
    String? phoneNumber,
    String? preferredContactMethod,
  }) async {
    emit(state.copyWith(submitMediaRequestStatus: RequestStatus.loading));
    final Either<ApiException, CampaignMediaRequest> result = await _repository
        .createMediaRequest(
          note: note,
          services: services,
          dialCode: dialCode,
          phoneNumber: phoneNumber,
          preferredContactMethod: preferredContactMethod,
        );
    String? error;
    result.fold(
      (ApiException e) {
        error = e.message.toString();
        emit(
          state.copyWith(
            submitMediaRequestStatus: RequestStatus.failure,
            errorMessage: error,
          ),
        );
      },
      (CampaignMediaRequest req) {
        emit(
          state.copyWith(
            mediaRequest: req,
            submitMediaRequestStatus: RequestStatus.success,
            mediaRequestStatus: RequestStatus.success,
          ),
        );
        final String? mediaUrl = req.mediaUrl;
        if (mediaUrl != null &&
            !kIsWeb &&
            (Platform.isAndroid || Platform.isIOS)) {
          loadThumbnail(mediaUrl);
        }
      },
    );
    return error;
  }

  Future<String?> loadStats() async {
    emit(state.copyWith(statsStatus: RequestStatus.loading));

    // try to use campaign id from the loaded profile; if missing we still
    // call with a fallback of '0' which the server can ignore or treat as
    // no-stats.  This mirrors the previous behaviour that passed nothing.
    final String campaignId = state.profile?.id?.toString() ?? '0';

    final Either<ApiException, CampaignStats> result = await _reportRepository
        .getCampaignStats(campaignId);
    String? error;
    result.fold(
      (ApiException e) {
        error = e.message.toString();
        emit(
          state.copyWith(
            statsStatus: RequestStatus.failure,
            errorMessage: error,
          ),
        );
      },
      (CampaignStats stats) => emit(
        state.copyWith(statsStatus: RequestStatus.success, stats: stats),
      ),
    );
    return error;
  }

  /// fetch all campaigns the salon can choose from
  Future<String?> loadAvailableCampaigns() async {
    emit(state.copyWith(availableStatus: RequestStatus.loading));
    final Either<ApiException, List<AvailableCampaign>> result =
        await _repository.getAvailableCampaigns();
    String? error;
    result.fold(
      (ApiException e) {
        error = e.message.toString();
        emit(
          state.copyWith(
            availableStatus: RequestStatus.failure,
            errorMessage: error,
          ),
        );
      },
      (List<AvailableCampaign> list) => emit(
        state.copyWith(
          availableStatus: RequestStatus.success,
          availableCampaigns: list,
          selectedCategoryId: state.selectedCategoryId == null
              ? list.firstOrNull?.categories
                    ?.firstWhereOrNull(
                      (CampaignCategory cat) =>
                          cat.type == CampaignType.premium,
                    )
                    ?.id
              : null,
        ),
      ),
    );
    return error;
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
      final String endpoint = url.contains('tiktok.com')
          ? 'https://www.tiktok.com/oembed'
          : 'https://www.youtube.com/oembed';
      try {
        final http.Response response = await http.get(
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
        final Directory tempDir = await getTemporaryDirectory();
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
      Metadata? data = await MetadataFetch.extract(url);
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
