import 'package:auto_route/auto_route.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/branches/cubit/branches_cubit.dart';
import 'package:salon_template/modules/branches/widgets/organization_card.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';

@RoutePage()
class BranchesView extends StatefulWidget {
  final String? invitationCode;
  const BranchesView({
    super.key,
    @QueryParam('invite_code') this.invitationCode,
  });

  @override
  State<BranchesView> createState() => _BranchesViewState();
}

class _BranchesViewState extends State<BranchesView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x26000000),
                          offset: Offset(0, -4),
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
    final AppServices appServices = GetIt.I.get<AppServices>();
    final Salon currentSalon = appServices.salon ?? kNullSalon;
    final String userId = appServices.user?.id ?? '';
    final String salonId = currentSalon.id ?? '';

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.your_salons.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: BlocProvider<BranchesCubit>(
          create: (BuildContext context) => BranchesCubit(
            SalonRepository(
              userId: userId,
              salonId: salonId,
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            ),
            inviteCode: widget.invitationCode,
          )..loadBranches(),
          child: MultiBlocListener(
            listeners: <BlocListener<dynamic, dynamic>>[
              // Handle invite code join result
              BlocListener<BranchesCubit, BranchesState>(
                listenWhen: (BranchesState previous, BranchesState current) =>
                    previous.joinStatus != current.joinStatus ||
                    previous.errorMessage != current.errorMessage,
                listener: (BuildContext context, BranchesState state) {
                  if (state.joinStatus.isFailure &&
                      widget.invitationCode != null &&
                      state.errorMessage != null) {
                    context.showErrorSnackBar(message: state.errorMessage!);
                  } else if (state.joinStatus.isSuccess) {
                    context.showSuccessSnackBar(
                      message: LocaleKeys.join_request_sent.tr(),
                    );
                    context.read<BranchesCubit>().loadBranches();
                  }
                },
              ),
              // Handle invitation notifications
              BlocListener<BranchesCubit, BranchesState>(
                listenWhen: (BranchesState previous, BranchesState current) =>
                    current.hasNewInvitations && !previous.hasNewInvitations,
                listener: (BuildContext context, BranchesState state) {
                  // Show notifications for salon invitations (join requests from users)
                  if (state.salonInvitations.isNotEmpty ||
                      state.userInvitations.isNotEmpty) {
                    _showInvitationToast(
                      context: context,
                      title: LocaleKeys.join_requests.tr(),
                      onTap: () =>
                          context.router.push(const UserInvitationsRoute()),
                    );
                  }

                  // Mark invitations as shown after displaying toasts
                  context.read<BranchesCubit>().markInvitationsShown();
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
                                  .read<BranchesCubit>()
                                  .loadBranches();
                              return IndicatorResult.success;
                            } catch (_) {
                              return IndicatorResult.fail;
                            }
                          },
                          childBuilder:
                              (
                                BuildContext context,
                                ScrollPhysics physics,
                              ) => ListView(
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
                                        PatternGridTile(
                                          position:
                                              PatternGridTilePosition.first,
                                          icon: Icons.group_add,
                                          title: LocaleKeys.join_requests.tr(),
                                          onTap: () => context.router.push(
                                            const OrganizationInvitesRoute(),
                                          ),
                                        ),
                                        PatternGridTile(
                                          position:
                                              PatternGridTilePosition.last,
                                          icon: Icons.person_add_alt_1_outlined,
                                          title: LocaleKeys
                                              .salon_invitation_request
                                              .tr(),
                                          onTap: () => context.router.push(
                                            const UserInvitationsRoute(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  BorderlessTextField(
                                    controller: _searchController,
                                    labelWidget: Text(LocaleKeys.search.tr()),
                                    prefixWidget: const Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        end: 8.0,
                                      ),

                                      child: Icon(Icons.search, size: 20),
                                    ),
                                    suffixWidget:
                                        ValueListenableBuilder<
                                          TextEditingValue
                                        >(
                                          valueListenable: _searchController,
                                          builder:
                                              (
                                                BuildContext context,
                                                TextEditingValue value,
                                                Widget? child,
                                              ) => value.text.isEmpty
                                              ? const SizedBox.shrink()
                                              : IconButton(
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
                                        ),
                                    onChanged: (String value) => context
                                        .read<BranchesCubit>()
                                        .setSearchQuery(value),
                                  ),

                                  const Gap(20),
                                  if (state.status.isLoading &&
                                      state.organizations == null)
                                    ...List<Widget>.generate(
                                      3,
                                      (int index) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12.0,
                                        ),
                                        child: OrganizationCard(
                                          organization:
                                              DummyData.organizations.first,
                                          isLoading: true,
                                          isExpanded: true,
                                          onSelect: () {},
                                        ),
                                      ),
                                    )
                                  else if (salons.isEmpty)
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 40.0,
                                        ),
                                        child: Text(
                                          LocaleKeys.there_is_no_data.tr(),
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                        ),
                                      ),
                                    )
                                  else
                                    ...organizations.map(
                                      (Organization org) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12.0,
                                        ),
                                        child: OrganizationCard(
                                          organization: org,
                                          isExpanded:
                                              state.expandedOrganizationId ==
                                              org.id,
                                          onSelect: () async {
                                            if (org.id.isNotBlank) {
                                              await context
                                                  .read<BranchesCubit>()
                                                  .selectOrganization(
                                                    org.id ?? '',
                                                  );
                                            }
                                          },

                                          onBranchSelect: (Salon s) async {
                                            await context
                                                .read<BranchesCubit>()
                                                .selectBranch(s);
                                          },
                                          switchingBranchId:
                                              state.switchingBranchId,
                                          onAddBranch: () {
                                            logger.i('Navigating to onboarding flow for new branch creation under organization ${org.name} (ID: ${org.id})');
                                            context.router.push(
                                              OnboardingRoute(
                                                flowType: OnboardingFlowType
                                                    .newBranch,
                                                organizationId: org.id,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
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
                  child: ElevatedButton(
                    onPressed: () => context.appRouter.push(
                      OnboardingRoute(
                        flowType: OnboardingFlowType.newOrganization,
                      ),
                    ),
                    child: Text(LocaleKeys.add_salon.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
