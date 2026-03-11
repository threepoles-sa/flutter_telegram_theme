import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/app_shell_route_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/branches/cubit/branches_cubit.dart';
import 'package:salon_template/modules/branches/widgets/organization_card.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';

@RoutePage()
class BranchesView extends StatefulWidget {
  /// The public invitation code for joining a salon.
  final String? salonInvitationCode;

  const BranchesView({
    super.key,
    @QueryParam('salon_code') this.salonInvitationCode,
  });

  @override
  State<BranchesView> createState() => _BranchesViewState();
}

class _BranchesViewState extends State<BranchesView> {
  final AppServices _appServices = GetIt.I.get<AppServices>();
  final TextEditingController _searchController = TextEditingController();

  Future<void> _reloadBranches([BranchesCubit? branchesCubit]) async {
    try {
      if (!mounted) {
        return;
      }

      await (branchesCubit ?? context.read<BranchesCubit>()).reloadAllData();
    } catch (e, stackTrace) {
      logger.e('Error reloading branches', error: e, stackTrace: stackTrace);
    }
  }

  Future<void> _reloadAppShell() async {
    if (!mounted) {
      return;
    }

    await AppShellRouteHelper.replaceWithNavigationShell(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onLogout(BuildContext context) async {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isSwitchUserEnable =
        _appServices.authSettings?.isSwitchUserEnable ?? false;
    final StackRouter router = context.router;
    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.logout_confirmation_title.tr(),
      height: 220,
      widget: (BuildContext sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            LocaleKeys.logout_confirmation_message.tr(),
            style: textTheme.titleLarge,
            softWrap: true,
            maxLines: 4,
          ),
          SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kRedColor,
                      foregroundColor: kWhiteColor,
                      side: BorderSide.none,
                    ),
                    onPressed: () async {
                      router.root.maybePop();
                      try {
                        await _appServices.signOut(
                          isLogoutPermanently: !isSwitchUserEnable,
                        );
                      } finally {
                        if (isSwitchUserEnable) {
                          await router.root.replaceAll(<PageRouteInfo<dynamic>>[
                            const SwitchAccountRoute(),
                          ]);
                        } else {
                          await router.root.replaceAll(<PageRouteInfo<dynamic>>[
                            OnboardingRoute(isLoginMode: true),
                          ]);
                        }
                      }
                    },
                    child: Text(LocaleKeys.sign_out.tr()),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(sheetContext).maybePop(),
                    child: Text(LocaleKeys.cancel.tr()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInvitationToast({
    required BuildContext context,
    required String title,
    required VoidCallback onTap,
  }) {
    toastification.showCustom(
      context: context,
      autoCloseDuration: const Duration(seconds: 10),
      alignment: const Alignment(0, 0.88),
      dismissDirection: DismissDirection.vertical,
      builder: (BuildContext context, ToastificationItem item) {
        double dy = 0;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (_) {
                  // pause auto-close timer while user interacts
                  try {
                    item.pause();
                  } catch (_) {}
                },
                onVerticalDragUpdate: (DragUpdateDetails details) {
                  setState(() => dy += details.delta.dy);
                },
                onVerticalDragEnd: (DragEndDetails details) {
                  final bool swipedFarEnough = dy.abs() > 80;
                  final bool swipedFastEnough =
                      details.primaryVelocity != null &&
                      details.primaryVelocity!.abs() > 400;
                  if (swipedFarEnough || swipedFastEnough) {
                    toastification.dismiss(item);
                    return;
                  }

                  // animate back to origin
                  setState(() => dy = 0);

                  // resume auto-close timer
                  try {
                    item.start();
                  } catch (_) {}
                },
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: dy),
                  duration: const Duration(milliseconds: 180),
                  builder: (BuildContext context, double value, Widget? child) {
                    final double opacity = (1 - (value.abs() / 400)).clamp(
                      0.0,
                      1.0,
                    );
                    return Transform.translate(
                      offset: Offset(0, value),
                      child: Opacity(opacity: opacity, child: child),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: context.appColors.shadow,
                          offset: const Offset(0, -4),
                          blurRadius: 50,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: PlatformMessageCard(
                        margin: EdgeInsets.zero,
                        padding: const EdgeInsets.all(12),
                        leading: SvgPicture.asset(
                          AppStrings.mapBeautySalonIcon,
                          width: 30,
                          height: 30,
                        ),
                        title: Text(LocaleKeys.salon_invitation_request.tr()),
                        description: Text(title),
                        primaryActionText: LocaleKeys.view.tr(),
                        secondaryActionText: LocaleKeys.hide.tr(),
                        onPrimaryAction: () {
                          // Ensure toast is dismissed before navigation
                          toastification.dismiss(item);
                          onTap();
                        },
                        onSecondaryAction: () => toastification.dismiss(item),
                      ),
                    ),
                  ),
                ),
              ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final Salon currentSalon = _appServices.salon ?? kNullSalon;
    final String userId = _appServices.user?.id ?? '';
    final String salonId = currentSalon.id ?? '';
    final bool canPop = context.appRouter.canPop();

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.your_salons.tr()),
          leading: canPop ? NavigationHelper.buildBackButton(context) : null,
          actions: <Widget>[
            if (!canPop)
              IconButton(
                icon: const Icon(Icons.logout_outlined),
                color: kRedColor,
                onPressed: () => _onLogout(context),
                tooltip: LocaleKeys.sign_out.tr(),
              ),
          ],
        ),
        body: BlocProvider<BranchesCubit>(
          create: (BuildContext context) => BranchesCubit(
            SalonRepository(
              userId: userId,
              salonId: salonId,
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            ),
            salonInvitationCode: widget.salonInvitationCode,
          )..loadBranches(),
          child: MultiBlocListener(
            listeners: <BlocListener<dynamic, dynamic>>[
              // Handle invite code join result
              BlocListener<BranchesCubit, BranchesState>(
                listenWhen: (BranchesState previous, BranchesState current) =>
                    previous.joinStatus != current.joinStatus ||
                    previous.errorMessage != current.errorMessage,
                listener: (BuildContext context, BranchesState state) {
                  if (state.joinStatus.isSuccess) {
                    context.showSuccessSnackBar(
                      message: LocaleKeys.join_request_sent.tr(),
                    );
                    context.read<BranchesCubit>().loadBranches();
                  }
                },
              ),

              // When a pending invitation is set (e.g., deep link resolved), show a bottom sheet with actions.
              BlocListener<BranchesCubit, BranchesState>(
                listenWhen: (BranchesState previous, BranchesState current) =>
                    current.hasNewInvitations && !previous.hasNewInvitations ||
                    previous.pendingInvitationResponse !=
                            current.pendingInvitationResponse &&
                        current.pendingInvitationResponse != null,
                listener: (BuildContext context, BranchesState state) async {
                  if (state.pendingInvitationResponse != null) {
                    // If there's a pending invitation response (e.g., from deep link), show the sheet immediately
                    final BranchesCubit branchesCubit = context
                        .read<BranchesCubit>();
                    await CustomBottomSheet.show(
                      context,
                      isDismissible: false,
                      enableDrag: false,
                      height: 600,
                      title: LocaleKeys.invitation_request_title.tr(),
                      cancelText: LocaleKeys.hide.tr(),
                      onCancel: (BuildContext ctx) =>
                          branchesCubit.clearPendingInvitationResponse(),
                      widget: (BuildContext sheetCtx) => BlocProvider.value(
                        value: branchesCubit,
                        child: BlocBuilder<BranchesCubit, BranchesState>(
                          builder: (BuildContext sheetCtx, BranchesState sheetState) {
                            final InvitationRequest? pending =
                                sheetState.pendingInvitationResponse;
                            final Salon? salon = pending?.salon;
                            final String salonName = salon?.name ?? '';
                            final String title = salonName.isNotEmpty
                                ? salonName
                                : LocaleKeys.salon_invitation_request.tr();

                            return Column(
                              spacing: 16,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Lottie.asset(
                                  AppStrings.shareLottie,
                                  width: 250,
                                  height: 250,
                                  fit: BoxFit.contain,
                                ),

                                // Main title
                                Text(
                                  LocaleKeys.invitation_request_message.tr(),
                                  style: context.appTextStyles.titleMedium
                                      .copyWith(
                                        color: context.appColors.onSurface,
                                      ),
                                  textAlign: TextAlign.center,
                                ),

                                // Salon card
                                PlatformMessageCard(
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
                                                    context.locale.languageCode,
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
                                                return effectiveSubtitle != null
                                                    ? Text(
                                                        effectiveSubtitle,
                                                        style: context
                                                            .appTextStyles
                                                            .labelMedium,
                                                      )
                                                    : kEmptyWidget;
                                              },
                                        )
                                      : null,
                                ),
                                const Spacer(),

                                // Accept / Reject buttons at the bottom
                                Row(
                                  spacing: 16,
                                  children: <Widget>[
                                    Expanded(
                                      child: IndicatorButton(
                                        onPressed:
                                            sheetState.isRejectingInvitation ||
                                                sheetState.isAcceptingInvitation
                                            ? () {}
                                            : () async {
                                                final bool
                                                success = await branchesCubit
                                                    .managePendingInvitation(
                                                      action:
                                                          InvitationRequestResponse
                                                              .reject,
                                                    );
                                                if (success) {
                                                  // close only the sheet
                                                  Navigator.of(
                                                    sheetCtx,
                                                  ).maybePop();
                                                  // show success snackbar
                                                  context.showSuccessSnackBar(
                                                    message: LocaleKeys
                                                        .invitation_rejected_successfully
                                                        .tr(),
                                                  );
                                                }
                                              },
                                        isLoading:
                                            sheetState.isRejectingInvitation,
                                        text: LocaleKeys.reject.tr(),
                                        onLoadingText: LocaleKeys.confirming
                                            .tr(),
                                        outlined: true,
                                      ),
                                    ),

                                    Expanded(
                                      child: IndicatorButton(
                                        onPressed:
                                            sheetState.isAcceptingInvitation ||
                                                sheetState.isRejectingInvitation
                                            ? () {}
                                            : () async {
                                                final bool
                                                success = await branchesCubit
                                                    .managePendingInvitation(
                                                      action:
                                                          InvitationRequestResponse
                                                              .accept,
                                                    );
                                                if (success) {
                                                  Navigator.of(
                                                    sheetCtx,
                                                  ).maybePop();
                                                  context.showSuccessSnackBar(
                                                    message: LocaleKeys
                                                        .invitation_accepted_successfully
                                                        .tr(),
                                                  );
                                                }
                                              },
                                        isLoading:
                                            sheetState.isAcceptingInvitation,
                                        text: LocaleKeys.accept.tr(),
                                        onLoadingText: LocaleKeys.confirming
                                            .tr(),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    );
                  }
                },
              ),

              // Handle invitation notifications
              BlocListener<BranchesCubit, BranchesState>(
                listenWhen: (BranchesState previous, BranchesState current) =>
                    current.hasNewInvitations && !previous.hasNewInvitations ||
                    previous.pendingInvitationResponse !=
                            current.pendingInvitationResponse &&
                        current.pendingInvitationResponse != null,
                listener: (BuildContext context, BranchesState state) async {
                  if (state.pendingInvitationResponse == null &&
                      state.salonInvitations.isNotEmpty) {
                    // Show notifications for salon invitations (join requests from users)
                    _showInvitationToast(
                      context: context,
                      title: LocaleKeys.invitation_request_message.tr(),
                      onTap: () => context.router.push(
                        const UsersToOrganizationJoinRequestsRoute(),
                      ),
                    );
                    // Mark invitations as shown after displaying toasts
                    context.read<BranchesCubit>().markInvitationsShown();
                  }
                },
              ),

              // Keep the sheet open when managing invitation fails and show error
              BlocListener<BranchesCubit, BranchesState>(
                listenWhen: (BranchesState previous, BranchesState current) =>
                    // previous.joinStatus != current.joinStatus &&
                    // current.joinStatus.isFailure &&
                    // current.pendingInvitationResponse != null &&
                    current.errorMessage != previous.errorMessage &&
                    current.errorMessage != null,
                listener: (BuildContext context, BranchesState state) {
                  context.showErrorSnackBar(
                    message: state.errorMessage ?? LocaleKeys.error.tr(),
                  );
                },
              ),
            ],
            child: Column(
              children: <Widget>[
                Expanded(
                  child: BlocBuilder<BranchesCubit, BranchesState>(
                    builder: (BuildContext context, BranchesState state) {
                      if (state.status.isFailure) {
                        return Center(
                          child: Padding(
                            padding: kScaffoldPadding,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  state.errorMessage ?? LocaleKeys.error.tr(),
                                  style: textTheme.titleLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => context
                                      .read<BranchesCubit>()
                                      .loadBranches(),
                                  child: Text(LocaleKeys.retry.tr()),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final List<Organization> organizations =
                          state.filteredOrganizations ??
                          state.organizations ??
                          <Organization>[];
                      final List<Salon> salons = organizations
                          .expand((Organization o) => o.salons)
                          .toList();
                      return SafeArea(
                        child: EasyRefresh.builder(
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
                            triggerOffset: 24,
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
                                    style: context.appTextStyles.titleMedium
                                        .copyWith(
                                          color: context
                                              .appColors
                                              .onSurfaceSecondary,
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
                              final BranchesCubit cubit = context
                                  .read<BranchesCubit>();
                              await cubit.reloadAllData();

                              if (cubit.state.status.isFailure) {
                                return IndicatorResult.fail;
                              }

                              return IndicatorResult.success;
                            } catch (_) {
                              return IndicatorResult.fail;
                            }
                          },
                          childBuilder: (BuildContext context, ScrollPhysics physics) => ListView(
                            physics: physics,
                            padding: kScaffoldPadding,
                            children: <Widget>[
                              const HeaderLocator(),
                              const Gap(26),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16.0,
                                ),
                                child: PatternGrid(
                                  children: <Widget>[
                                    // PatternGridTile(
                                    //   position: PatternGridTilePosition.first,
                                    //   icon: Icons.group_add,
                                    //   title: LocaleKeys.join_requests.tr(),
                                    //   onTap: () => context.router.push(
                                    //     const UsersToOrganizationJoinRequestsRoute(),
                                    //   ),
                                    // ),
                                    PatternGridTile(
                                      iconWidget: Center(
                                        child: SvgPicture.asset(
                                          AppStrings.mingCutInviteIcon,
                                          width: 20,
                                          height: 20,
                                          color: context.appColors.onSurface,
                                        ),
                                      ),
                                      title: LocaleKeys.join_requests_received
                                          .tr(),
                                      onTap: () {
                                        context.router.push(
                                          const UsersToOrganizationJoinRequestsRoute(),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ).webMax(),

                              BlocSelector<
                                BranchesCubit,
                                BranchesState,
                                RequestStatus
                              >(
                                selector: (BranchesState state) =>
                                    state.searchRequestStatus,

                                builder:
                                    (
                                      BuildContext context,
                                      RequestStatus state,
                                    ) {
                                      final bool hasQuery =
                                          _searchController.text.isNotEmpty;
                                      return BorderlessTextField(
                                        controller: _searchController,
                                        labelWidget: Text(
                                          LocaleKeys.search.tr(),
                                        ),
                                        prefixWidget: const Padding(
                                          padding: EdgeInsetsDirectional.only(
                                            end: 8.0,
                                          ),

                                          child: Icon(Icons.search, size: 20),
                                        ),
                                        suffixWidget: SuperAnimatedListSwitcher(
                                          currentIndex: state.isLoading
                                              ? 0
                                              : hasQuery
                                              ? 1
                                              : 2,
                                          animations: <SuperAnimationStep>[
                                            const SuperAnimationStep.slide(
                                              begin: Offset(-0.2, 0),
                                              end: Offset(0, 0),
                                              curve: Curves.easeOut,
                                            ),
                                            const SuperAnimationStep.fade(
                                              begin: 0,
                                              end: 1,
                                              curve: Curves.easeOut,
                                            ),
                                          ],
                                          items: <Widget>[
                                            Padding(
                                              key: const ValueKey<int>(0),
                                              padding: const EdgeInsets.all(
                                                4.0,
                                              ),
                                              child:
                                                  LoadingAnimationWidget.fourRotatingDots(
                                                    key: const ValueKey<int>(0),
                                                    size: 24,
                                                    color: context
                                                        .appTheme
                                                        .primaryColor,
                                                  ),
                                            ),
                                            IconButton(
                                              key: const ValueKey<int>(1),
                                              icon: const Icon(
                                                Icons.clear,
                                                size: 20,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                context
                                                    .read<BranchesCubit>()
                                                    .setSearchQuery('');
                                              },
                                            ),

                                            const Icon(
                                              key: ValueKey<int>(2),
                                              Icons.search,
                                            ),
                                          ],
                                        ),
                                        onChanged: (String value) => context
                                            .read<BranchesCubit>()
                                            .setSearchQuery(value),
                                      );
                                    },
                              ).webMax(),

                              const Gap(20),
                              if (state.status.isLoading &&
                                  state.organizations == null)
                                LayoutBuilder(
                                  builder:
                                      (
                                        BuildContext context,
                                        BoxConstraints constraints,
                                      ) {
                                        final int perRow =
                                            (constraints.maxWidth /
                                                    kMinItemWidthRGL)
                                                .floor()
                                                .clamp(1, kMaxItemsPerRowRGL);
                                        final double itemWidth = perRow == 1
                                            ? constraints.maxWidth
                                            : (constraints.maxWidth -
                                                      (perRow - 1) *
                                                          kHorizontalGridSpacingRGL) /
                                                  perRow;
                                        return Wrap(
                                          spacing: kHorizontalGridSpacingRGL,
                                          runSpacing: kVerticalGridSpacingRGL,
                                          children: List<Widget>.generate(
                                            3,
                                            (int index) => SizedBox(
                                              width: itemWidth,
                                              child: OrganizationCard(
                                                organization: DummyData
                                                    .organizations
                                                    .first,
                                                isLoading: true,
                                                isExpanded: true,
                                                onSelect: () {},
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                )
                              else if (salons.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 40.0,
                                    ),
                                    child: Text(
                                      LocaleKeys.there_is_no_data.tr(),
                                      style: context.appTextStyles.titleMedium
                                          .copyWith(
                                            color: context
                                                .appColors
                                                .onSurfaceSecondary,
                                          ),
                                    ),
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder:
                                      (
                                        BuildContext context,
                                        BoxConstraints constraints,
                                      ) {
                                        final int perRow =
                                            (constraints.maxWidth /
                                                    kMinItemWidthRGL)
                                                .floor()
                                                .clamp(1, kMaxItemsPerRowRGL);
                                        final double itemWidth = perRow == 1
                                            ? constraints.maxWidth
                                            : (constraints.maxWidth -
                                                      (perRow - 1) *
                                                          kHorizontalGridSpacingRGL) /
                                                  perRow;
                                        return Wrap(
                                          spacing: kHorizontalGridSpacingRGL,
                                          runSpacing: kVerticalGridSpacingRGL,
                                          children: organizations
                                              .map(
                                                (Organization org) => SizedBox(
                                                  width: itemWidth,
                                                  child: OrganizationCard(
                                                    activeBranchId:
                                                        _appServices.salon?.id,
                                                    organization: org,
                                                    canGetTrial:
                                                        state
                                                            .trialAvailabilityByOrganizationId[org
                                                            .id] ??
                                                        true,
                                                    isExpanded:
                                                        state
                                                                .activeOrganization
                                                                ?.id ==
                                                            org.id ||
                                                        state.expandedOrganizationId ==
                                                            org.id,
                                                    onSelect: () async {
                                                      if (org.id.isNotBlank) {
                                                        await context
                                                            .read<
                                                              BranchesCubit
                                                            >()
                                                            .selectOrganization(
                                                              org.id ?? '',
                                                            );
                                                      }
                                                    },
                                                    onBranchSelect: (Salon s) async {
                                                      final bool
                                                      switched = await context
                                                          .read<BranchesCubit>()
                                                          .selectBranch(s);
                                                      if (switched) {
                                                        await _reloadAppShell();
                                                      }
                                                    },
                                                    switchingBranchId:
                                                        state.switchingBranchId,
                                                    onAddBranch: () async {
                                                      if (org
                                                              .subscription
                                                              ?.isActive ==
                                                          true) {
                                                        await context.router.push(
                                                          OnboardingRoute(
                                                            flowType:
                                                                OnboardingFlowType
                                                                    .newBranch,
                                                            organizationId:
                                                                org.id,
                                                            organizationName:
                                                                org.name,
                                                          ),
                                                        );
                                                        final BranchesCubit
                                                        branchesCubit = context
                                                            .read<
                                                              BranchesCubit
                                                            >();
                                                        await _reloadBranches(
                                                          branchesCubit,
                                                        );
                                                      } else {
                                                        PremiumHelper.showPremiumSheet(
                                                          context,
                                                          canSubscribe:
                                                              PermissionHelper
                                                                  .canManageSubscription,
                                                        );
                                                      }
                                                    },
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        );
                                      },
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Create Organization Button
                SafeArea(
                  top: false,
                  minimum: kScaffoldPadding,
                  child: BlocBuilder<BranchesCubit, BranchesState>(
                    buildWhen:
                        (BranchesState previous, BranchesState current) =>
                            previous.status != current.status,
                    builder: (BuildContext context, BranchesState state) =>
                        ElevatedButton(
                          onPressed: () async {
                            final BranchesCubit branchesCubit = context
                                .read<BranchesCubit>();
                            await context.router.push(
                              OnboardingRoute(
                                flowType: OnboardingFlowType.newOrganization,
                              ),
                            );

                            await _reloadBranches(branchesCubit);
                          },
                          child: Text(LocaleKeys.add_salon.tr()),
                        ),
                  ),
                ).webMax(),
              ],
            ),
          ),
        )
      ),
    );
  }
}
