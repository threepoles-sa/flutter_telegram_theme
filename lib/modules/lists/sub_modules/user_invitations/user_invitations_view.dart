import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/user_invitations/cubit/user_invitations_cubit.dart';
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
class UserInvitationsView extends StatefulWidget {
  const UserInvitationsView({super.key});

  @override
  State<UserInvitationsView> createState() => _UserInvitationsViewState();
}

class _UserInvitationsViewState extends State<UserInvitationsView> {
  Future<bool> _showInvitationConfirmSheet({
    required UserInvitationsCubit cubit,
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    bool isDanger = false,
    Future<void> Function()? onConfirmAction,
  }) async {
    bool isLoading = false;
    final dynamic result = await CustomBottomSheet.show(
      context,
      title: title,
      height: 260,
      widget: (BuildContext sheetContext) {
        final TextTheme textTheme = sheetContext.textTheme;

        return BlocProvider<UserInvitationsCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (BuildContext ctx, StateSetter setState) => Column(
              spacing: 20,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  message,
                  style: textTheme.bodyLarge,
                  textAlign: TextAlign.start,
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
                          if (isLoading) return;

                          // If no action provided, simply confirm and close.
                          if (onConfirmAction == null) {
                            Navigator.of(sheetContext).maybePop(true);
                            return;
                          }

                          setState(() => isLoading = true);

                          try {
                            await onConfirmAction.call();

                            // Check cubit state for outcome (manage runs via cubit)
                            final UserInvitationsState curState = sheetContext
                                .read<UserInvitationsCubit>()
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
                        text: isDanger ? confirmText : confirmText,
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
  }) async {
    final String invitationId = invitation.id ?? '';
    if (invitationId.isEmpty) {
      return;
    }

    final bool isAccept = action == InvitationRequestResponse.accept;
    final bool confirmed = await _showInvitationConfirmSheet(
      context: context,
      cubit: context.read<UserInvitationsCubit>(),
      title: isAccept
          ? LocaleKeys.accept_invitation_title.tr()
          : LocaleKeys.reject_invitation_title.tr(),
      message: isAccept
          ? LocaleKeys.accept_invitation_message.tr()
          : LocaleKeys.reject_invitation_message.tr(),
      confirmText: isAccept ? LocaleKeys.accept.tr() : LocaleKeys.reject.tr(),
      isDanger: !isAccept,
      onConfirmAction: () => context.read<UserInvitationsCubit>().manage(
        invitationId: invitationId,
        action: action,
      ),
    );

    if (!confirmed) {
      return;
    }

    if (isAccept) {
      final User? user = invitation.user;
      if (user != null) {
        await _showRoleAssignmentSheet(
          context: context,
          user: user,
          salonId: salonId,
          currentUserId: currentUserId,
        );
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
        BlocProvider<UserInvitationsCubit>(
          create: (BuildContext context) => UserInvitationsCubit(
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
        appBar: AppBar(title: Text(LocaleKeys.join_requests.tr())),
        body: Column(
          children: <Widget>[
            Expanded(
              child: BlocConsumer<UserInvitationsCubit, UserInvitationsState>(
                listener: (BuildContext context, UserInvitationsState state) {},
                builder: (BuildContext context, UserInvitationsState state) {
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
                            phone.isNotEmpty ? phone.formatPhoneNumber : '',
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
                            padding: const EdgeInsets.symmetric(horizontal: 12),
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
                      processedText: LocaleKeys.refreshed_successfully.tr(),
                      failedText: LocaleKeys.failed_refreshed.tr(),
                      noMoreText: LocaleKeys.no_more_data.tr(),
                      messageText: LocaleKeys.loading.tr(),
                    ),
                    onRefresh: () async {
                      try {
                        await context.read<UserInvitationsCubit>().load();
                        return IndicatorResult.success;
                      } catch (_) {
                        return IndicatorResult.fail;
                      }
                    },
                    childBuilder: (BuildContext context, ScrollPhysics physics) {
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
                                title: LocaleKeys.no_join_requests.tr(),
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
                        separatorBuilder: (BuildContext context, int index) =>
                            kGap10,
                        itemBuilder: (BuildContext context, int index) {
                          // HeaderLocator at position 0
                          if (index == 0) {
                            return const HeaderLocator();
                          }

                          final InvitationRequest inv = invites[index - 1];
                          final User? user = inv.user;

                          // User display values
                          final String name =
                              user?.name ??
                              user?.email ??
                              LocaleKeys.salon_invitation_request.tr();
                          final String? phone = user?.fullPhoneNumber;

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
                              phone?.formatPhoneNumber ?? user?.email ?? '',
                              style: const TextStyle(fontSize: 13),
                              textDirection: TextDirection.ltr,
                            ),
                            secondaryActionText: LocaleKeys.reject.tr(),
                            onSecondaryAction: () => _handleInvitationAction(
                              context: context,
                              invitation: inv,
                              action: InvitationRequestResponse.reject,
                              salonId: salonId,
                              currentUserId: userId,
                            ),
                            primaryActionText: LocaleKeys.accept.tr(),
                            onPrimaryAction: () => _handleInvitationAction(
                              context: context,
                              invitation: inv,
                              action: InvitationRequestResponse.accept,
                              salonId: salonId,
                              currentUserId: userId,
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            // Public invitation link copy section
            BlocBuilder<UserInvitationsCubit, UserInvitationsState>(
              buildWhen:
                  (
                    UserInvitationsState previous,
                    UserInvitationsState current,
                  ) =>
                      previous.showCodeCopied != current.showCodeCopied ||
                      previous.publicLink != current.publicLink,
              builder: (BuildContext context, UserInvitationsState state) {
                final String? publicLink = state.publicLink;
                if (publicLink == null) {
                  return const SizedBox.shrink();
                }
                return SafeArea(
                  top: false,
                  minimum: const EdgeInsets.symmetric(horizontal: 12),
                  child: Builder(
                    builder: (BuildContext ctx) {
                      final UserInvitationsState s = context
                          .watch<UserInvitationsCubit>()
                          .state;
                      final bool busy = s.isPublicLinkBusy;

                      return Row(
                        spacing: 14,
                        children: <Widget>[
                          // Share public link button
                          Expanded(
                            child: ElevatedButton.icon(
                              style: kElevatedOutlinedButtonTheme,
                              onPressed: busy
                                  ? null
                                  : () async {
                                      // Use cubit to track a single busy flag
                                      final UserInvitationsCubit cubit = context
                                          .read<UserInvitationsCubit>();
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

                          // Copy public link button
                          Expanded(
                            child: ElevatedButton(
                              onPressed: (busy || s.showCodeCopied)
                                  ? null
                                  : () async {
                                      final UserInvitationsCubit cubit = context
                                          .read<UserInvitationsCubit>();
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

                                        // Copied state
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
