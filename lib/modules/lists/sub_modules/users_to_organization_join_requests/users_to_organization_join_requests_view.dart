import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/users_to_organization_join_requests/cubit/users_to_organization_join_requests_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

@RoutePage()
class UsersToOrganizationJoinRequestsView extends StatefulWidget {
  const UsersToOrganizationJoinRequestsView({super.key});

  @override
  State<UsersToOrganizationJoinRequestsView> createState() =>
      _UsersToOrganizationJoinRequestsViewState();
}

class _UsersToOrganizationJoinRequestsViewState
    extends State<UsersToOrganizationJoinRequestsView> {
  Future<bool> _showInvitationConfirmSheet({
    required UsersToOrganizationJoinRequestsCubit cubit,
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    InvitationRequestResponse action = InvitationRequestResponse.accept,
    Future<void> Function()? onConfirmAction,
  }) async {
    bool isLoading = false;
    final dynamic result = await CustomBottomSheet.show(
      context,
      title: title,
      height: 380,
      widget: (BuildContext sheetContext) {
        final TextTheme textTheme = sheetContext.textTheme;

        return BlocProvider<UsersToOrganizationJoinRequestsCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (BuildContext ctx, StateSetter setState) => Column(
              spacing: 20,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                action.isAccept
                    ? SvgPicture.asset(
                        AppStrings.successfulAddingImage,
                        height: 120,
                        width: 120,
                      )
                    : Lottie.asset(
                        AppStrings.warningLottie,
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                        repeat: false,
                      ),
                Text(
                  message,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const Spacer(),
                Row(
                  spacing: 12,
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(sheetContext).maybePop(false),
                        child: Text(LocaleKeys.cancel.tr()),
                      ),
                    ),

                    Expanded(
                      child: IndicatorButton(
                        isLoading: isLoading,
                        onPressed: () async {
                          if (isLoading) {
                            return;
                          }

                          // If no action provided, simply confirm and close.
                          if (onConfirmAction == null) {
                            Navigator.of(sheetContext).maybePop(true);
                            return;
                          }

                          setState(() => isLoading = true);

                          try {
                            await onConfirmAction.call();

                            // Check cubit state for outcome (manage runs via cubit)
                            final UsersToOrganizationJoinRequestsState
                            curState = sheetContext
                                .read<UsersToOrganizationJoinRequestsCubit>()
                                .state;

                            if (curState.manageStatus ==
                                RequestStatus.success) {
                              Navigator.of(sheetContext).maybePop(true);
                            } else {
                              sheetContext.showErrorSnackBar(
                                message:
                                    curState.manageError ??
                                    LocaleKeys.error_happened.tr(),
                              );
                              setState(() => isLoading = false);
                            }
                          } catch (_) {
                            sheetContext.showErrorSnackBar(
                              message: LocaleKeys.error_happened.tr(),
                            );
                            setState(() => isLoading = false);
                          }
                        },
                        text: confirmText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    return (result as bool?) ?? false;
  }

  Future<void> _showRoleAssignmentSheet({
    required BuildContext context,
    required User user,
    required String salonId,
    required String currentUserId,
  }) async {
    if (!GetIt.I.isRegistered<AvailableRolesCubit>()) {
      return;
    }
    final String targetUserId = user.id ?? '';
    if (targetUserId.isEmpty) {
      return;
    }

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.assign_role_title.tr(),
      height: 520,
      widget: (BuildContext sheetContext) =>
          BlocBuilder<AvailableRolesCubit, AvailableRolesState>(
            builder: (BuildContext context, AvailableRolesState rolesState) {
              if (rolesState.isLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (rolesState.requestStatus.isFailure) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    rolesState.errorMessage ?? LocaleKeys.error.tr(),
                    style: sheetContext.textTheme.bodyMedium?.copyWith(
                      color: kRedColor,
                    ),
                  ),
                );
              }

              final List<UserRole> roles = rolesState.roles.isNotEmpty
                  ? rolesState.roles
                  : <UserRole>[
                      const UserRole(value: 'specialist', name: 'specialist'),
                    ];

              if (roles.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(LocaleKeys.there_is_no_data.tr()),
                );
              }

              UserRole? selectedRole;
              bool isSaving = false;

              return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  selectedRole ??= roles.first;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        LocaleKeys.assign_role_message.tr(),
                        style: sheetContext.textTheme.bodyLarge,
                      ),
                      kGap10,
                      ...roles.map(
                        (UserRole role) => RadioListTile<UserRole>(
                          value: role,
                          groupValue: selectedRole,
                          onChanged: isSaving
                              ? null
                              : (UserRole? value) => setState(() {
                                  selectedRole = value;
                                }),
                          title: Text(
                            role.name.isNotEmpty == true
                                ? role.name
                                : role.value,
                          ),
                        ),
                      ),
                      kGap10,
                      Row(
                        spacing: 12,
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSaving
                                  ? null
                                  : () => Navigator.of(sheetContext).maybePop(),
                              child: Text(LocaleKeys.cancel.tr()),
                            ),
                          ),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      if (selectedRole == null) {
                                        sheetContext.showErrorSnackBar(
                                          message: LocaleKeys
                                              .please_select_a_role_for_member
                                              .tr(),
                                        );
                                        return;
                                      }
                                      setState(() => isSaving = true);
                                      final UserRepository userRepository =
                                          UserRepository(
                                            apiBaseHelper:
                                                GetIt.I<ApiBaseHelper>(),
                                            salonId: salonId,
                                            userId: currentUserId,
                                          );

                                      final Either<ApiException, void> result =
                                          await userRepository.setUserRole(
                                            userId: targetUserId,
                                            roles: <UserRole>[selectedRole!],
                                          );

                                      if (!sheetContext.mounted) {
                                        return;
                                      }

                                      result.fold(
                                        (ApiException l) {
                                          sheetContext.showErrorSnackBar(
                                            message: l.message,
                                          );
                                          setState(() => isSaving = false);
                                        },
                                        (_) {
                                          sheetContext.showSuccessSnackBar(
                                            message: LocaleKeys
                                                .role_updated_successfully
                                                .tr(),
                                          );
                                          Navigator.of(sheetContext).maybePop();
                                        },
                                      );
                                    },
                              child: isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: kWhiteColor,
                                      ),
                                    )
                                  : Text(LocaleKeys.assign_role_confirm.tr()),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          ),
    );
  }

  Future<void> _handleInvitationAction({
    required BuildContext context,
    required InvitationRequest invitation,
    required InvitationRequestResponse action,
    required String salonId,
    required String currentUserId,
    String? confirmTitle,
    String? confirmMessage,
  }) async {
    final String invitationId = invitation.id ?? '';
    if (invitationId.isEmpty) {
      return;
    }

    final bool isAccept = action.isAccept;
    final bool isCancel = action.isCancel;
    final String title =
        confirmTitle ??
        (isAccept
            ? LocaleKeys.accept_invitation_title.tr()
            : isCancel
            ? LocaleKeys.cancel_invitation_title.tr()
            : LocaleKeys.reject_invitation_title.tr());
    final String message =
        confirmMessage ??
        (isAccept
            ? LocaleKeys.accept_invitation_message.tr()
            : isCancel
            ? LocaleKeys.cancel_invitation_message.tr()
            : LocaleKeys.reject_invitation_message.tr());

    final bool confirmed = await _showInvitationConfirmSheet(
      context: context,
      cubit: context.read<UsersToOrganizationJoinRequestsCubit>(),
      title: title,
      message: message,
      confirmText: isAccept ? LocaleKeys.accept.tr() : LocaleKeys.reject.tr(),
      action: action,
      onConfirmAction: () => context
          .read<UsersToOrganizationJoinRequestsCubit>()
          .manage(invitationId: invitationId, action: action),
    );

    if (!confirmed) {
      return;
    }

    if (isAccept) {
      final User? user = invitation.user;
      if (user != null) {
        // Only show role-assignment to premium salons
        if (PremiumHelper.isPremiumUser) {
          await _showRoleAssignmentSheet(
            context: context,
            user: user,
            salonId: salonId,
            currentUserId: currentUserId,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final AppServices appServices = GetIt.I.get<AppServices>();
    final String userId = appServices.user?.id ?? '';
    final String salonId = appServices.salon?.id ?? '';

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<UsersToOrganizationJoinRequestsCubit>(
          create: (BuildContext context) =>
              UsersToOrganizationJoinRequestsCubit(
                SalonRepository(
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  salonId: salonId,
                  userId: userId,
                ),
              )..load(),
        ),
        if (GetIt.I.isRegistered<AvailableRolesCubit>())
          BlocProvider<AvailableRolesCubit>.value(
            value: GetIt.I<AvailableRolesCubit>(),
          ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.join_requests_received.tr())),
        // (module renamed — display label updated)
        body: Column(
          children: <Widget>[
            Expanded(
              child:
                  BlocConsumer<
                    UsersToOrganizationJoinRequestsCubit,
                    UsersToOrganizationJoinRequestsState
                  >(
                    listener:
                        (
                          BuildContext context,
                          UsersToOrganizationJoinRequestsState state,
                        ) {},
                    builder:
                        (
                          BuildContext context,
                          UsersToOrganizationJoinRequestsState state,
                        ) {
                          final List<InvitationRequest> invites =
                              state.invites ?? <InvitationRequest>[];
                          if (state.status == RequestStatus.loading &&
                              state.invites == null) {
                            // Show skeleton placeholders matching PlatformMessageCard layout
                            return ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: 3,
                              separatorBuilder: (_, _) => kGap10,
                              itemBuilder: (BuildContext context, int index) {
                                // Use shared DummyData users for placeholders so previews match app data
                                final User user = DummyData.users.first;
                                final String name = user.name;
                                final String phone = user.phoneNumber ?? '';

                                return PlatformMessageCard(
                                  isLoading: true,
                                  margin: EdgeInsets.zero,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  ),
                                  leading: Avatar(name: user.name, size: 40),
                                  title: Text(name),
                                  description: Text(
                                    phone.isNotEmpty
                                        ? phone.formatPhoneNumber
                                        : '',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                );
                              },
                            );
                          }

                          return EasyRefresh.builder(
                            refreshOnStart: false,
                            resetAfterRefresh: true,
                            callRefreshOverOffset: 80,
                            scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                                const ScrollBehavior(),
                            header: ClassicHeader(
                              position: IndicatorPosition.locator,
                              showMessage: false,
                              safeArea: true,
                              clamping: false,
                              spacing: 0,
                              triggerOffset: 40,
                              textBuilder:
                                  (
                                    BuildContext context,
                                    IndicatorState state,
                                    String text,
                                  ) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      text,
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kDarkWhiteColor500,
                                      ),
                                    ),
                                  ),
                              dragText: LocaleKeys.pull_to_refresh.tr(),
                              armedText: LocaleKeys.drop_to_refresh.tr(),
                              readyText: LocaleKeys.refreshing.tr(),
                              processingText: LocaleKeys.refreshing.tr(),
                              processedText: LocaleKeys.refreshed_successfully
                                  .tr(),
                              failedText: LocaleKeys.failed_refreshed.tr(),
                              noMoreText: LocaleKeys.no_more_data.tr(),
                              messageText: LocaleKeys.loading.tr(),
                            ),
                            onRefresh: () async {
                              try {
                                await context
                                    .read<
                                      UsersToOrganizationJoinRequestsCubit
                                    >()
                                    .load();
                                return IndicatorResult.success;
                              } catch (_) {
                                return IndicatorResult.fail;
                              }
                            },
                            childBuilder:
                                (BuildContext context, ScrollPhysics physics) {
                                  // If the request failed, show an error state inside the refreshable area
                                  if (state.status == RequestStatus.failure) {
                                    return ListView(
                                      physics: physics,
                                      padding: const EdgeInsets.all(12),
                                      children: <Widget>[
                                        const HeaderLocator(),
                                        const Gap(150),

                                        Center(
                                          child: Text(
                                            state.errorMessage ??
                                                LocaleKeys.error_happened.tr(),
                                          ),
                                        ),
                                      ],
                                    );
                                  }

                                  // If there are no invites, show the empty state inside the refreshable area
                                  if (invites.isEmpty) {
                                    return ListView(
                                      physics: physics,
                                      padding: const EdgeInsets.all(12),
                                      children: <Widget>[
                                        const HeaderLocator(),
                                        const Gap(150),

                                        Center(
                                          child: EmptyState(
                                            title: LocaleKeys.no_join_requests
                                                .tr(),
                                          ),
                                        ),
                                      ],
                                    );
                                  }

                                  // Normal list with invites
                                  return ListView.separated(
                                    physics: physics,
                                    padding: const EdgeInsets.all(12),
                                    itemCount: invites.length + 1,
                                    separatorBuilder:
                                        (BuildContext context, int index) =>
                                            kGap10,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                          // HeaderLocator at position 0
                                          if (index == 0) {
                                            return const HeaderLocator();
                                          }

                                          final InvitationRequest inv =
                                              invites[index - 1];

                                          final User? user = inv.user;

                                          // User display values
                                          final String name =
                                              user?.name ??
                                              user?.email ??
                                              LocaleKeys
                                                  .salon_invitation_request
                                                  .tr();
                                          final String? phone =
                                              user?.fullPhoneNumber;

                                          return PlatformMessageCard(
                                            margin: EdgeInsets.zero,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12,
                                              horizontal: 12,
                                            ),
                                            leading: Avatar(
                                              imageUrl: user?.imgUrl,
                                              name: user?.name,
                                              size: 40,
                                            ),
                                            title: Text(name),
                                            description: Text(
                                              phone?.formatPhoneNumber ??
                                                  user?.email ??
                                                  '',
                                              style: const TextStyle(
                                                fontSize: 13,
                                              ),
                                              textDirection: TextDirection.ltr,
                                            ),
                                            secondaryActionText: LocaleKeys
                                                .reject
                                                .tr(),
                                            onSecondaryAction: () =>
                                                _handleInvitationAction(
                                                  context: context,
                                                  invitation: inv,
                                                  action:
                                                      InvitationRequestResponse
                                                          .cancel,
                                                  salonId: salonId,
                                                  currentUserId: userId,
                                                ),
                                            primaryActionText: LocaleKeys.accept
                                                .tr(),
                                            onPrimaryAction: () =>
                                                _handleInvitationAction(
                                                  context: context,
                                                  invitation: inv,
                                                  action:
                                                      InvitationRequestResponse
                                                          .accept,
                                                  salonId: salonId,
                                                  currentUserId: userId,
                                                  confirmTitle: LocaleKeys
                                                      .accept_invitation_title
                                                      .tr(),
                                                  confirmMessage: LocaleKeys
                                                      .accept_invitation_message
                                                      .tr(),
                                                ),
                                          );
                                        },
                                  );
                                },
                          );
                        },
                  ),
            ),

            BlocBuilder<
              UsersToOrganizationJoinRequestsCubit,
              UsersToOrganizationJoinRequestsState
            >(
              buildWhen:
                  (
                    UsersToOrganizationJoinRequestsState previous,
                    UsersToOrganizationJoinRequestsState current,
                  ) =>
                      previous.showCodeCopied != current.showCodeCopied ||
                      previous.publicLink != current.publicLink ||
                      previous.isPublicLinkBusy != current.isPublicLinkBusy,
              builder: (BuildContext context, UsersToOrganizationJoinRequestsState state) {
                final String? publicLink = state.publicLink;
                if (publicLink == null) {
                  return const SizedBox.shrink();
                }

                return SafeArea(
                  top: false,
                  minimum: const EdgeInsets.symmetric(horizontal: 12),
                  child: Builder(
                    builder: (BuildContext ctx) {
                      final UsersToOrganizationJoinRequestsState s = context
                          .watch<UsersToOrganizationJoinRequestsCubit>()
                          .state;
                      final bool busy = s.isPublicLinkBusy;

                      return Row(
                        spacing: 14,
                        children: <Widget>[
                          Expanded(
                            child: ElevatedButton.icon(
                              style: kElevatedOutlinedButtonTheme,
                              onPressed: busy
                                  ? null
                                  : () async {
                                      final UsersToOrganizationJoinRequestsCubit
                                      cubit = context
                                          .read<
                                            UsersToOrganizationJoinRequestsCubit
                                          >();
                                      cubit.setPublicLinkBusy(true);
                                      try {
                                        await SharePlus.instance.share(
                                          ShareParams(text: publicLink),
                                        );
                                      } catch (_) {
                                        // ignore share errors
                                      } finally {
                                        cubit.setPublicLinkBusy(false);
                                      }
                                    },
                              icon: busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.share),
                              label: Text(LocaleKeys.share_app.tr()),
                            ),
                          ),

                          Expanded(
                            child: ElevatedButton(
                              onPressed: (busy || s.showCodeCopied)
                                  ? null
                                  : () async {
                                      final UsersToOrganizationJoinRequestsCubit
                                      cubit = context
                                          .read<
                                            UsersToOrganizationJoinRequestsCubit
                                          >();
                                      cubit.setPublicLinkBusy(true);
                                      HapticFeedback.mediumImpact();
                                      try {
                                        await Clipboard.setData(
                                          ClipboardData(text: publicLink),
                                        );
                                        cubit.markCodeCopied();
                                      } catch (_) {
                                        // ignore
                                      } finally {
                                        cubit.setPublicLinkBusy(false);
                                      }
                                    },
                              child: busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : SuperAnimatedListSwitcher(
                                      currentIndex: s.showCodeCopied ? 1 : 0,
                                      animations: <SuperAnimationStep>[
                                        const SuperAnimationStep.fade(),
                                        const SuperAnimationStep.scale(
                                          curve: Curves.easeInOut,
                                        ),
                                      ],
                                      items: <Widget>[
                                        Row(
                                          spacing: 8,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            const Icon(Icons.copy),
                                            Flexible(
                                              child: Text(
                                                LocaleKeys.copy_invite_link
                                                    .tr(),
                                                softWrap: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          spacing: 8,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: <Widget>[
                                            const Icon(Icons.check),
                                            Flexible(
                                              child: Text(
                                                LocaleKeys.code_copied.tr(),
                                                softWrap: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
