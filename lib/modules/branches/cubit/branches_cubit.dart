import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:sharik_app_core/data/extensions/organization_list_extension.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'branches_state.dart';

class BranchesCubit extends Cubit<BranchesState> {
  final SalonRepository salonRepository;
  final AppServices? _appServices = GetIt.I.isRegistered<AppServices>()
      ? GetIt.I<AppServices>()
      : null;
  final NavigationCubit? _navigationCubit =
      GetIt.I.isRegistered<NavigationCubit>()
      ? GetIt.I<NavigationCubit>()
      : null;

  BranchesCubit(this.salonRepository, {String? inviteCode})
    : super(const BranchesState()) {
    // If an invite code is provided at construction time, trigger join.
    if (inviteCode != null && inviteCode.isNotEmpty) {
      // Fire-and-forget: join process updates cubit state when done.
      joinByInviteCode(inviteCode);
    }
    // Fetch invitations on initialization
    _fetchInvitations();
  }

  Future<void> loadBranches() async {
    emit(
      state.copyWith(status: RequestStatus.loading, clearErrorMessage: true),
    );

    final Either<ApiException, List<Organization>> result =
        await salonRepository.getOrganizations();

    result.fold(
      (ApiException error) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (List<Organization> organizations) {
        emit(
          state.copyWith(
            status: RequestStatus.success,
            organizations: organizations,
            expandedOrganizationId: organizations.activeOrganization?.id,
            filteredOrganizations: _applyFilter(
              organizations,
              state.searchQuery,
            ),
          ),
        );
      },
    );
  }

  void setSearchQuery(String query) {
    final String normalized = query.trim();
    emit(
      state.copyWith(
        searchQuery: normalized,
        filteredOrganizations: _applyFilter(
          state.organizations ?? <Organization>[],
          normalized,
        ),
      ),
    );
  }

  Future<void> selectBranch(Salon salon) async {
    emit(state.copyWith(switchingBranchId: salon.id, clearErrorMessage: true));

    try {
      await _appServices?.updateSalon(salon);
      _navigationCubit?.setSalon(salon);

      emit(state.copyWith(switchingBranchId: null));
    } catch (error) {
      emit(
        state.copyWith(switchingBranchId: null, errorMessage: error.toString()),
      );
    } finally {
      emit(state.copyWith(clearSwitchingBranchId: true));
    }
  }

  Future<void> selectOrganization(String organizationId) async {
    emit(state.copyWith(expandedOrganizationId: organizationId));
  }

  Future<Either<ApiException, void>> joinByInviteCode(String code) async {
    emit(
      state.copyWith(
        joinStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<ApiException, void> result = await salonRepository
        .joinSalonByUrl(url: code);

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            joinStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
      },
      (_) {
        emit(state.copyWith(joinStatus: RequestStatus.success));
        // Reset transient status shortly after emitting so listeners can react once.
        Future.microtask(
          () => emit(state.copyWith(joinStatus: RequestStatus.initial)),
        );
      },
    );

    return result;
  }

  List<Organization>? _applyFilter(List<Organization> source, String query) {
    if (query.isEmpty) return null;

    final String lowered = query.toLowerCase();
    final List<Organization> result = <Organization>[];

    for (final Organization org in source) {
      final List<Salon> filtered = org.salons
          .where((Salon salon) => salon.name.toLowerCase().contains(lowered))
          .toList();

      if (filtered.isNotEmpty) {
        result.add(org.copyWith(salons: filtered));
      }
    }

    return result;
  }

  /// Fetch both salon and user invitations on initialization
  Future<void> _fetchInvitations() async {
    try {
      // Run both requests in parallel
      final List<Either<ApiException, List<InvitationRequest>>> results =
          await Future.wait(<Future<Either<ApiException, List<InvitationRequest>>>>[
            salonRepository.getSalonInvitations(),
            salonRepository.getUserInvitations(),
          ]);

      final Either<ApiException, List<InvitationRequest>>
      salonInvitationsResult = results[0];
      final Either<ApiException, List<InvitationRequest>>
      userInvitationsResult = results[1];

      final List<InvitationRequest> salonInvitations = salonInvitationsResult
          .fold(
            (_) => <InvitationRequest>[],
            (List<InvitationRequest> invitations) => invitations,
          );

      final List<InvitationRequest> userInvitations = userInvitationsResult
          .fold(
            (_) => <InvitationRequest>[],
            (List<InvitationRequest> invitations) => invitations,
          );

      // Only emit if there are invitations
      logger.i('Fetched ${salonInvitations.length} salon invitations and '
          '${userInvitations.length} user invitations');
      if (salonInvitations.isNotEmpty || userInvitations.isNotEmpty) {
        emit(
          state.copyWith(
            salonInvitations: salonInvitations,
            userInvitations: userInvitations,
            hasNewInvitations: true,
          ),
        );
      }
    } catch (_) {
      // Non-fatal: ignore unexpected errors to avoid breaking the branches screen
    }
  }

  /// Mark invitations as shown (called after toasts are displayed)
  void markInvitationsShown() {
    emit(state.copyWith(hasNewInvitations: false));
  }
}
