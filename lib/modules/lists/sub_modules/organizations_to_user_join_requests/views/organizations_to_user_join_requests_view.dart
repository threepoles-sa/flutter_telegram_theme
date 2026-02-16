import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/organizations_to_user_join_requests/cubit/organizations_to_user_join_requests_cubit.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

@RoutePage()
class OrganizationsToUserJoinRequestsView extends StatefulWidget {
  final String? userInvitationCode;

  const OrganizationsToUserJoinRequestsView({
    super.key,
    @QueryParam('user_code') this.userInvitationCode,
  });

  @override
  State<OrganizationsToUserJoinRequestsView> createState() =>
      _OrganizationsToUserJoinRequestsViewState();
}

class _OrganizationsToUserJoinRequestsViewState
    extends State<OrganizationsToUserJoinRequestsView> {
  Future<bool> _showInvitationConfirmSheet({
    required OrganizationsToUserJoinRequestsCubit cubit,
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

        return BlocProvider<OrganizationsToUserJoinRequestsCubit>.value(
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

                          if (onConfirmAction == null) {
                            Navigator.of(sheetContext).maybePop(true);
                            return;
                          }

                          setState(() => isLoading = true);

                          try {
                            await onConfirmAction();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).maybePop(true);
                            }
                          } catch (_) {
                            setState(() => isLoading = false);
                            if (sheetContext.mounted) {
                              sheetContext.showErrorSnackBar(
                                message: LocaleKeys.error_happened.tr(),
                              );
                            }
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

  Future<void> _handleInvitationAction({
    required BuildContext context,
    required InvitationRequest invitation,
    required InvitationRequestResponse action,
  }) async {
    final String invitationId = invitation.code ?? '';
    if (invitationId.isEmpty) {
      return;
    }

    final bool isAccept = action == InvitationRequestResponse.accept;
    await _showInvitationConfirmSheet(
      context: context,
      cubit: context.read<OrganizationsToUserJoinRequestsCubit>(),
      title: isAccept
          ? LocaleKeys.accept_invitation_title.tr()
          : LocaleKeys.reject_invitation_title.tr(),
      message: isAccept
          ? LocaleKeys.accept_invitation_message.tr()
          : LocaleKeys.reject_invitation_message.tr(),
      confirmText: isAccept ? LocaleKeys.accept.tr() : LocaleKeys.reject.tr(),
      isDanger: !isAccept,
      onConfirmAction: () => context
          .read<OrganizationsToUserJoinRequestsCubit>()
          .manage(invitationId: invitationId, action: action),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final AppServices appServices = GetIt.I.get<AppServices>();
    final String userId = appServices.user?.id ?? '';
    final String salonId = appServices.salon?.id ?? '';
    final String? userInvitationCodeFromQuery = widget.userInvitationCode;

    return BlocProvider<OrganizationsToUserJoinRequestsCubit>(
      create: (BuildContext context) => OrganizationsToUserJoinRequestsCubit(
        SalonRepository(
          apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          salonId: salonId,
          userId: userId,
        ),
        userInvitationCode: userInvitationCodeFromQuery,
      )..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.join_requests.tr()),
        ),
        // (module renamed — display label updated)
        body: Column(
          children: <Widget>[
            Expanded(
              child:
                  BlocConsumer<
                    OrganizationsToUserJoinRequestsCubit,
                    OrganizationsToUserJoinRequestsState
                  >(
                    listenWhen:
                        (
                          OrganizationsToUserJoinRequestsState previous,
                          OrganizationsToUserJoinRequestsState current,
                        ) => previous.manageStatus != current.manageStatus,
                    listener:
                        (
                          BuildContext context,
                          OrganizationsToUserJoinRequestsState state,
                        ) {
                          if (state.manageStatus == RequestStatus.success) {
                            String message = LocaleKeys.success.tr();

                            // Show specific message based on the action performed
                            if (state.lastAction?.isAccept ?? false) {
                              message = LocaleKeys
                                  .invitation_accepted_successfully
                                  .tr();
                            } else if (state.lastAction?.isReject ?? false) {
                              message = LocaleKeys
                                  .invitation_rejected_successfully
                                  .tr();
                            } else if (state.lastAction?.isCancel ?? false) {
                              message = LocaleKeys
                                  .invitation_cancelled_successfully
                                  .tr();
                            }

                            context.showSuccessSnackBar(message: message);
                          } else if (state.manageStatus ==
                              RequestStatus.failure) {
                            context.showErrorSnackBar(
                              message:
                                  state.manageError ??
                                  LocaleKeys.error_happened.tr(),
                            );
                          }
                        },
                    builder:
                        (
                          BuildContext context,
                          OrganizationsToUserJoinRequestsState state,
                        ) {
                          final List<InvitationRequest> invites =
                              state.invites ?? <InvitationRequest>[];
                          if (state.status == RequestStatus.loading &&
                              state.invites == null) {
                            return ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: 3,
                              separatorBuilder: (_, __) => kGap10,
                              itemBuilder: (BuildContext context, int index) {
                                final User user = DummyData.users.first;
                                final String name = user.name;
                                final String phone = user.phoneNumber ?? '';

                                return PlatformMessageCard(
                                  isLoading: true,
                                  margin: EdgeInsets.zero,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  leading: Avatar(name: user.name, size: 40),
                                  title: Text(name),
                                  description: Text(
                                    phone,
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
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: textTheme.bodySmall?.color,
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
                                      OrganizationsToUserJoinRequestsCubit
                                    >()
                                    .load();
                                return IndicatorResult.success;
                              } catch (_) {
                                return IndicatorResult.fail;
                              }
                            },
                            childBuilder:
                                (BuildContext context, ScrollPhysics physics) {
                                  // Failure state inside the refreshable area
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

                                  // Empty state inside the refreshable area
                                  if ((state.invites ?? <InvitationRequest>[])
                                      .isEmpty) {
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
                                    itemBuilder: (BuildContext context, int index) {
                                      if (index == 0) {
                                        return const HeaderLocator();
                                      }

                                      final InvitationRequest inv =
                                          invites[index - 1];

                                      // Display salon name and user info
                                      final Salon? salon = inv.salon;
                                      final String salonName =
                                          salon?.name ?? '';
                                      final String title = salonName.isNotEmpty
                                          ? salonName
                                          : LocaleKeys.salon_invitation_request
                                                .tr();

                                      return PlatformMessageCard(
                                        margin: EdgeInsets.zero,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                          horizontal: 12,
                                        ),
                                        leading: Avatar(
                                          name: title,
                                          imageUrl: salon?.imagePath,
                                          size: 40,
                                        ),
                                        title: Text(title),
                                        description:
                                            salon
                                                    ?.placeGeometry
                                                    ?.address
                                                    .isNotBlank ==
                                                true
                                            ? FutureBuilder<String?>(
                                                future:
                                                    salon?.placeGeometry
                                                        ?.getReadableAddress(
                                                          context
                                                              .locale
                                                              .languageCode,
                                                        ) ??
                                                    Future.value(null),
                                                builder:
                                                    (
                                                      BuildContext context,
                                                      AsyncSnapshot<String?>
                                                      asyncSnapshot,
                                                    ) {
                                                      final String?
                                                      effectiveSubtitle =
                                                          asyncSnapshot.data;
                                                      return effectiveSubtitle !=
                                                              null
                                                          ? Text(
                                                              effectiveSubtitle,
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        13,
                                                                  ),
                                                            )
                                                          : kEmptyWidget;
                                                    },
                                              )
                                            : null,
                                        secondaryActionText: LocaleKeys.reject
                                            .tr(),
                                        onSecondaryAction: () =>
                                            _handleInvitationAction(
                                              context: context,
                                              invitation: inv,
                                              action: InvitationRequestResponse
                                                  .reject,
                                            ),
                                        primaryActionText: LocaleKeys.accept
                                            .tr(),
                                        onPrimaryAction: () =>
                                            _handleInvitationAction(
                                              context: context,
                                              invitation: inv,
                                              action: InvitationRequestResponse
                                                  .accept,
                                            ),
                                      );
                                    },
                                  );
                                },
                          );
                        },
                  ),
            ),
            // Public invitation link copy section (moved from User Invites)
            BlocBuilder<
              OrganizationsToUserJoinRequestsCubit,
              OrganizationsToUserJoinRequestsState
            >(
              buildWhen:
                  (
                    OrganizationsToUserJoinRequestsState previous,
                    OrganizationsToUserJoinRequestsState current,
                  ) =>
                      previous.showCodeCopied != current.showCodeCopied ||
                      previous.publicLink != current.publicLink,
              builder: (BuildContext context, OrganizationsToUserJoinRequestsState state) {
                final String? publicLink = state.publicLink;
                if (publicLink == null) {
                  return const SizedBox.shrink();
                }

                return SafeArea(
                  top: false,
                  minimum: const EdgeInsets.symmetric(horizontal: 12),
                  child: Builder(
                    builder: (BuildContext ctx) {
                      final OrganizationsToUserJoinRequestsState s = context
                          .watch<OrganizationsToUserJoinRequestsCubit>()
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
                                      final OrganizationsToUserJoinRequestsCubit
                                      cubit = context
                                          .read<
                                            OrganizationsToUserJoinRequestsCubit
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

                          // Copy public link button
                          Expanded(
                            child: ElevatedButton(
                              onPressed: (busy || s.showCodeCopied)
                                  ? null
                                  : () async {
                                      final OrganizationsToUserJoinRequestsCubit
                                      cubit = context
                                          .read<
                                            OrganizationsToUserJoinRequestsCubit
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
