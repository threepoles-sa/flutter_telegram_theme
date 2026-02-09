import 'package:auto_route/auto_route.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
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
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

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
          child: BlocListener<BranchesCubit, BranchesState>(
            listenWhen: (BranchesState previous, BranchesState current) =>
                previous.joinStatus != current.joinStatus ||
                previous.errorMessage != current.errorMessage,
            listener: (BuildContext context, BranchesState state) {
              // Handle invite code join result
              if (state.joinStatus.isFailure &&
                  widget.invitationCode != null &&
                  state.errorMessage != null) {
                context.showErrorSnackBar(message: state.errorMessage!);
              } else if (state.joinStatus.isSuccess) {
                // Show localized success message and reload branches
                context.showSuccessSnackBar(
                  message: LocaleKeys.join_request_sent.tr(),
                );
                context.read<BranchesCubit>().loadBranches();
              }
            },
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
                                          onAddBranch: () =>
                                              context.router.push(
                                                OnboardingRoute(
                                                  flowType: OnboardingFlowType
                                                      .newBranch,
                                                ),
                                              ),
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
