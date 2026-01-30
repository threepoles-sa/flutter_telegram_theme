import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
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
import 'package:salon_template/helper/salon_setup_helper.dart';
import 'package:salon_template/modules/branches/cubit/branches_cubit.dart';
import 'package:salon_template/modules/branches/widgets/organization_card.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:sharik_app_core/data/extensions/organization_list_extension.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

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
          )..loadBranches(),
          child: BlocBuilder<BranchesCubit, BranchesState>(
            builder: (BuildContext context, BranchesState state) {
              final Organization? activeOrganization =
                  state.organizations?.activeOrganization;
              if (state.status.isLoading && state.organizations == null) {
                // Show shimmering skeletons using BranchCard with dummy salon data
                return SafeArea(
                  child: ListView(
                    padding: kScaffoldPadding,
                    children: List<Widget>.generate(
                      3,
                      (int index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: OrganizationCard(
                          organization: DummyData.organizations.first,
                          isCurrent: false,
                          isSwitching: false,
                          isLoading: true,
                          onSelect: () {},
                        ),
                      ),
                    ),
                  ),
                );
              }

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
                          onPressed: () =>
                              context.read<BranchesCubit>().loadBranches(),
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
                child: RefreshIndicator(
                  onRefresh: () => context.read<BranchesCubit>().loadBranches(),
                  child: ListView(
                    padding: kScaffoldPadding,
                    children: <Widget>[
                      BorderlessTextField(
                        controller: _searchController,
                        labelWidget: Text(LocaleKeys.search.tr()),
                        prefixWidget: const Padding(
                          padding: EdgeInsetsDirectional.only(end: 8.0),
                          child: Icon(Icons.search, size: 20),
                        ),
                        suffixWidget: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _searchController,
                          builder:
                              (
                                BuildContext context,
                                TextEditingValue value,
                                Widget? child,
                              ) => value.text.isEmpty
                              ? const SizedBox.shrink()
                              : IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<BranchesCubit>()
                                        .setSearchQuery('');
                                  },
                                ),
                        ),
                        onChanged: (String value) =>
                            context.read<BranchesCubit>().setSearchQuery(value),
                      ),

                      const Gap(20),
                      if (salons.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40.0),
                            child: Text(
                              LocaleKeys.there_is_no_data.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                            ),
                          ),
                        )
                      else
                        ...organizations.map(
                          (Organization org) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: OrganizationCard(
                              organization: org,
                              isCurrent: activeOrganization?.id == org.id,
                              isSwitching: false,
                              onSelect: () async {
                                if (org.defaultSalon != null) {
                                  await context
                                      .read<BranchesCubit>()
                                      .selectBranch(org.defaultSalon!);
                                }
                              },
                              onBranchSelect: (Salon s) async {
                                await context
                                    .read<BranchesCubit>()
                                    .selectBranch(s);
                              },
                              switchingBranchId: state.switchingBranchId,
                              onAddBranch: () =>
                                  SalonSetupHelper.showNewSalonSetupSheet(
                                    context,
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
      ),
    );
  }
}

// BranchCard moved to lib/modules/branches/widgets/branch_card.dart
