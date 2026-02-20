import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invitations/invitation_request.dart';
import 'package:salon_template/data/models/invitations/invitation_request_response.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/users_to_organization_join_requests/cubit/users_to_organization_join_requests_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/animated_switch.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:shimmer/shimmer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

@RoutePage()
class SpecialistsManagementView extends StatefulWidget {
  final bool isSetup;
  final Function()? onSpecialistAdded;

  /// If true, indicates that this view is being used as a sub-module within another module.
  final bool isSubModule;
  final bool hideBottomAction;

  const SpecialistsManagementView({
    super.key,
    this.isSetup = false,
    this.isSubModule = false,
    this.onSpecialistAdded,
    this.hideBottomAction = false,
  });

  @override
  State<SpecialistsManagementView> createState() =>
      _SpecialistsManagementViewState();
}

class _SpecialistsManagementViewState extends State<SpecialistsManagementView>
    with AutomaticKeepAliveClientMixin {
  final AppServices appServices = GetIt.I<AppServices>();
  late User currentUser;
  late Salon salon;
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user!;
    salon = appServices.salon!;
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
    action: FunctionAction.other,
    showSheet: true,
    context: context,
  );

  Future<bool> _showInvitationConfirmSheet({
    required InvitationRequest invitation,
    required InvitationRequestResponse action,
  }) async {
    final UsersToOrganizationJoinRequestsCubit cubit = context
        .read<UsersToOrganizationJoinRequestsCubit>();

    final String title = action.isAccept
        ? LocaleKeys.accept_invitation_title.tr()
        : LocaleKeys.reject_invitation_title.tr();
    final String message = action.isAccept
        ? LocaleKeys.accept_invitation_message.tr()
        : LocaleKeys.reject_invitation_message.tr();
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
                    : SvgPicture.asset(
                        AppStrings.warningLottie,
                        height: 120,
                        width: 120,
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
                          if (isLoading) return;
                          setState(() => isLoading = true);
                          try {
                            final Either<String, void> result = await cubit
                                .manage(
                                  invitationId: invitation.id ?? '',
                                  action: action,
                                );
                            result.fold(
                              (String error) {
                                sheetContext.showErrorSnackBar(message: error);
                                setState(() => isLoading = false);
                              },
                              (_) {
                                Navigator.of(sheetContext).maybePop(true);
                              },
                            );
                          } catch (_) {
                            sheetContext.showErrorSnackBar(
                              message: LocaleKeys.error_happened.tr(),
                            );
                            setState(() => isLoading = false);
                          }
                        },
                        text: action.isAccept
                            ? LocaleKeys.accept.tr()
                            : LocaleKeys.reject.tr(),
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

  @override
  Widget build(BuildContext context) {
    super.build(context); // required for AutomaticKeepAliveClientMixin
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: widget.isSubModule
            ? null
            : AppBar(
                title: Text(LocaleKeys.team.tr()),
                leading: NavigationHelper.buildBackButton(context),
              ),
        body: Builder(
          builder: (BuildContext context) {
            // If a parent provided a SpecialistsManagementCubit (e.g., in FinancialHistoryView),
            // we should not create a new one here to avoid recreation on tab switches.
            bool hasAncestorSpecialistsCubit = true;
            try {
              context.read<SpecialistsManagementCubit>();
            } catch (_) {
              hasAncestorSpecialistsCubit = false;
            }

            final List<SingleChildWidget> providers = <SingleChildWidget>[
              if (!hasAncestorSpecialistsCubit)
                BlocProvider<SpecialistsManagementCubit>(
                  create: (BuildContext context) => SpecialistsManagementCubit(
                    UserRepository(
                      salonId: salon.id ?? '',
                      userId: currentUser.id,
                      apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
                    ),
                    isSetup: widget.isSetup,
                  ),
                ),

              BlocProvider<UsersToOrganizationJoinRequestsCubit>(
                create: (BuildContext context) =>
                    UsersToOrganizationJoinRequestsCubit(
                      SalonRepository(
                        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                        salonId: salon.id ?? '',
                        userId: currentUser.id,
                      ),
                    )..load(),
              ),

              // AvailableRolesCubit is provided by GetIt as a singleton; use value provider.
              BlocProvider<AvailableRolesCubit>.value(
                value: GetIt.I<AvailableRolesCubit>(),
              ),
            ];

            return MultiBlocProvider(
              providers: providers,
              child: Stack(
                children: <Widget>[
                  BlocBuilder<
                    SpecialistsManagementCubit,
                    SpecialistsManagementState
                  >(
                    buildWhen:
                        (
                          SpecialistsManagementState previous,
                          SpecialistsManagementState current,
                        ) =>
                            previous.moduleStatus != current.moduleStatus ||
                            previous.specialists != current.specialists,
                    builder: (BuildContext context, SpecialistsManagementState state) => Padding(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          // Specialists list
                          Flexible(
                            child:
                                BlocBuilder<
                                  SpecialistsManagementCubit,
                                  SpecialistsManagementState
                                >(
                                  buildWhen:
                                      (
                                        SpecialistsManagementState previous,
                                        SpecialistsManagementState current,
                                      ) =>
                                          previous.moduleStatus !=
                                              current.moduleStatus ||
                                          previous.specialists !=
                                              current.specialists,
                                  builder:
                                      (
                                        BuildContext context,
                                        SpecialistsManagementState state,
                                      ) => EasyRefresh.builder(
                                        refreshOnStart: true,
                                        scrollBehaviorBuilder:
                                            (ScrollPhysics? physics) =>
                                                const BouncingScrollBehavior(),
                                        scrollController: scrollController,
                                        onRefresh: () async => Future.wait(<
                                          Future<void>
                                        >[
                                          context
                                              .read<
                                                SpecialistsManagementCubit
                                              >()
                                              .getAllSpecialists(),
                                          context
                                              .read<
                                                UsersToOrganizationJoinRequestsCubit
                                              >()
                                              .load(),
                                        ]),
                                        header: ClassicHeader(
                                          position: IndicatorPosition.locator,
                                          showMessage: false,
                                          safeArea: true,
                                          clamping: true,
                                          spacing: 0,
                                          textBuilder:
                                              (
                                                BuildContext context,
                                                IndicatorState state,
                                                String text,
                                              ) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                child: Text(
                                                  text,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                ),
                                              ),
                                          dragText: LocaleKeys.pull_to_refresh
                                              .tr(),
                                          armedText: LocaleKeys.drop_to_refresh
                                              .tr(),
                                          readyText: LocaleKeys.refreshing.tr(),
                                          processingText: LocaleKeys.refreshing
                                              .tr(),
                                          processedText: LocaleKeys
                                              .refreshed_successfully
                                              .tr(),
                                        ),
                                        childBuilder:
                                            (
                                              BuildContext context,
                                              ScrollPhysics physics,
                                            ) => NestedScrollView(
                                              physics: physics,
                                              headerSliverBuilder:
                                                  (
                                                    BuildContext context,
                                                    bool innerBoxIsScrolled,
                                                  ) => <Widget>[
                                                    const HeaderLocator.sliver(
                                                      clearExtent: false,
                                                    ),
                                                  ],
                                              body: CustomScrollView(
                                                physics: physics,
                                                controller: scrollController,
                                                slivers: <Widget>[
                                                  // Join requests shown inline at top of list
                                                  BlocBuilder<
                                                    UsersToOrganizationJoinRequestsCubit,
                                                    UsersToOrganizationJoinRequestsState
                                                  >(
                                                    buildWhen:
                                                        (
                                                          UsersToOrganizationJoinRequestsState
                                                          previous,
                                                          UsersToOrganizationJoinRequestsState
                                                          current,
                                                        ) =>
                                                            previous.status !=
                                                                current
                                                                    .status ||
                                                            previous.invites !=
                                                                current.invites,
                                                    builder:
                                                        (
                                                          BuildContext ctx,
                                                          UsersToOrganizationJoinRequestsState
                                                          invitesState,
                                                        ) {
                                                          final List<
                                                            InvitationRequest
                                                          >
                                                          invites =
                                                              invitesState
                                                                  .invites ??
                                                              <
                                                                InvitationRequest
                                                              >[];
                                                          if (invites.isEmpty) {
                                                            return const SliverToBoxAdapter(
                                                              child:
                                                                  SizedBox.shrink(),
                                                            );
                                                          }

                                                          return SliverList(
                                                            delegate: SliverChildBuilderDelegate(
                                                              (
                                                                BuildContext
                                                                ctx,
                                                                int idx,
                                                              ) {
                                                                // idx==0 -> section title for join requests
                                                                if (idx == 0) {
                                                                  return Padding(
                                                                    padding:
                                                                        const EdgeInsets.fromLTRB(
                                                                          12,
                                                                          6,
                                                                          12,
                                                                          12,
                                                                        ),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      children: <Widget>[
                                                                        Text(
                                                                          LocaleKeys
                                                                              .join_requests_received
                                                                              .tr(),
                                                                          style:
                                                                              textTheme.titleMedium,
                                                                        ),
                                                                        Text(
                                                                          '(${invites.length})',
                                                                          style: textTheme.titleMedium?.copyWith(
                                                                            color:
                                                                                kDarkWhiteColor500,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  );
                                                                }

                                                                // invitation items (shift index by -1)
                                                                final InvitationRequest
                                                                inv =
                                                                    invites[idx -
                                                                        1];
                                                                final User?
                                                                user = inv.user;
                                                                final String
                                                                name =
                                                                    user?.name ??
                                                                    user?.email ??
                                                                    LocaleKeys
                                                                        .salon_invitation_request
                                                                        .tr();
                                                                final String?
                                                                phone = user
                                                                    ?.fullPhoneNumber;

                                                                return Padding(
                                                                  padding: const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        12.0,
                                                                    vertical:
                                                                        6.0,
                                                                  ),
                                                                  child: PlatformMessageCard(
                                                                    margin:
                                                                        EdgeInsets
                                                                            .zero,
                                                                    padding: const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          12,
                                                                      horizontal:
                                                                          12,
                                                                    ),
                                                                    leading: Avatar(
                                                                      imageUrl:
                                                                          user?.imgUrl,
                                                                      name: user
                                                                          ?.name,
                                                                      size: 40,
                                                                    ),
                                                                    title: Text(
                                                                      name,
                                                                    ),
                                                                    description: Text(
                                                                      phone?.formatPhoneNumber ??
                                                                          user?.email ??
                                                                          '',
                                                                      style: const TextStyle(
                                                                        fontSize:
                                                                            13,
                                                                      ),
                                                                      textDirection:
                                                                          TextDirection
                                                                              .ltr,
                                                                    ),
                                                                    secondaryActionText:
                                                                        LocaleKeys
                                                                            .reject
                                                                            .tr(),
                                                                    onSecondaryAction: () => _showInvitationConfirmSheet(
                                                                      invitation:
                                                                          inv,
                                                                      action: InvitationRequestResponse
                                                                          .reject,
                                                                    ),
                                                                    primaryActionText:
                                                                        LocaleKeys
                                                                            .accept
                                                                            .tr(),
                                                                    onPrimaryAction: () => _showInvitationConfirmSheet(
                                                                      invitation:
                                                                          inv,
                                                                      action: InvitationRequestResponse
                                                                          .accept,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                              childCount:
                                                                  invites
                                                                      .length +
                                                                  1,
                                                            ),
                                                          );
                                                        },
                                                  ),

                                                  // Specialists section title
                                                  SliverToBoxAdapter(
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.fromLTRB(
                                                            12,
                                                            6,
                                                            12,
                                                            12,
                                                          ),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: <Widget>[
                                                          Text(
                                                            LocaleKeys.all_team
                                                                .tr(),
                                                            style: textTheme
                                                                .titleMedium,
                                                          ),
                                                          Text(
                                                            '(${state.specialists.length})',
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor500,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),

                                                  state
                                                              .moduleStatus
                                                              .isLoading &&
                                                          state
                                                              .specialists
                                                              .isEmpty
                                                      ? ResponsiveSliverGridList(
                                                          minItemWidth:
                                                              kMinItemWidthRGL,
                                                          maxItemsPerRow:
                                                              kMaxItemsPerRowRGL,
                                                          verticalGridSpacing:
                                                              kVerticalGridSpacingRGL +
                                                              10,
                                                          sliverChildBuilderDelegateOptions:
                                                              kSliverChildBuilderDelegateOptionsRGL,
                                                          verticalGridMargin:
                                                              kVerticalGridMargin,
                                                          horizontalGridMargin:
                                                              5,
                                                          children: List<Widget>.generate(
                                                            10,
                                                            (
                                                              int i,
                                                            ) => CustomListTile(
                                                              leadingHeight: 80,
                                                              selectable: false,
                                                              margin: EdgeInsets
                                                                  .zero,
                                                              leading: Shimmer.fromColors(
                                                                baseColor:
                                                                    kBlackColor,
                                                                highlightColor:
                                                                    Colors
                                                                        .white,
                                                                child: Container(
                                                                  width: 80,
                                                                  height: 80,
                                                                  decoration: BoxDecoration(
                                                                    color: Colors
                                                                        .black
                                                                        .withOpacity(
                                                                          0.04,
                                                                        ),
                                                                    shape: BoxShape
                                                                        .circle,
                                                                  ),
                                                                ),
                                                              ),
                                                              title: Shimmer.fromColors(
                                                                baseColor:
                                                                    kBlackColor,
                                                                highlightColor:
                                                                    Colors
                                                                        .white,
                                                                child: Container(
                                                                  width: 80,
                                                                  height: 20,
                                                                  decoration: BoxDecoration(
                                                                    color: Colors
                                                                        .black
                                                                        .withOpacity(
                                                                          0.04,
                                                                        ),
                                                                    borderRadius:
                                                                        const BorderRadius.all(
                                                                          Radius.circular(
                                                                            6,
                                                                          ),
                                                                        ),
                                                                  ),
                                                                ),
                                                              ),
                                                              subTitle1: Shimmer.fromColors(
                                                                baseColor:
                                                                    kBlackColor,
                                                                highlightColor:
                                                                    Colors
                                                                        .white,
                                                                child: Container(
                                                                  width: 80,
                                                                  height: 20,
                                                                  decoration: BoxDecoration(
                                                                    color: Colors
                                                                        .black
                                                                        .withOpacity(
                                                                          0.04,
                                                                        ),
                                                                    borderRadius:
                                                                        const BorderRadius.all(
                                                                          Radius.circular(
                                                                            6,
                                                                          ),
                                                                        ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                      : ResponsiveSliverGridList(
                                                          minItemWidth:
                                                              kMinItemWidthRGL,
                                                          maxItemsPerRow:
                                                              kMaxItemsPerRowRGL,
                                                          verticalGridSpacing:
                                                              kVerticalGridSpacingRGL +
                                                              10,
                                                          sliverChildBuilderDelegateOptions:
                                                              kSliverChildBuilderDelegateOptionsRGL,
                                                          verticalGridMargin:
                                                              kVerticalGridMargin,
                                                          horizontalGridMargin:
                                                              5,
                                                          children: List<Widget>.generate(
                                                            state
                                                                .specialists
                                                                .length,
                                                            (int index) {
                                                              final User
                                                              specialist = state
                                                                  .specialists[index];

                                                              return Stack(
                                                                clipBehavior:
                                                                    Clip.none,
                                                                children: <Widget>[
                                                                  CustomListTile(
                                                                    leadingHeight:
                                                                        80,
                                                                    selectable:
                                                                        false,
                                                                    margin:
                                                                        EdgeInsets
                                                                            .zero,
                                                                    image:
                                                                        specialist
                                                                            .imgUrl
                                                                            .isBlank
                                                                        ? kPersonPlaceholder
                                                                              .image
                                                                        : CachedNetworkImageProvider(
                                                                            specialist.imgUrl ??
                                                                                '',
                                                                          ),
                                                                    title: Text(
                                                                      specialist
                                                                          .name,
                                                                      style: textTheme
                                                                          .titleMedium,
                                                                    ),
                                                                    subTitle1: RoleChips(
                                                                      roles: specialist
                                                                          .roles,
                                                                    ),
                                                                    trailing:
                                                                        BlocBuilder<
                                                                          SpecialistsManagementCubit,
                                                                          SpecialistsManagementState
                                                                        >(
                                                                          buildWhen:
                                                                              (
                                                                                SpecialistsManagementState
                                                                                previous,
                                                                                SpecialistsManagementState
                                                                                current,
                                                                              ) =>
                                                                                  previous.specialistAvailabilityStatus[specialist.id ??
                                                                                          ''] !=
                                                                                      current.specialistAvailabilityStatus[specialist.id ??
                                                                                          ''] ||
                                                                                  previous.moduleStatus !=
                                                                                      current.moduleStatus,
                                                                          builder:
                                                                              (
                                                                                BuildContext
                                                                                context,
                                                                                SpecialistsManagementState
                                                                                state,
                                                                              ) =>
                                                                                  PermissionHelper.hasPermission(
                                                                                    PermissionKey.activateDeactivateTeam,
                                                                                  )
                                                                                  ? SizedBox(
                                                                                      height: 32,
                                                                                      width: 80,
                                                                                      child: Align(
                                                                                        alignment: AlignmentDirectional.centerEnd,
                                                                                        child: AnimatedSwitch(
                                                                                          key: Key(
                                                                                            'specialist_active_switch_${specialist.id}',
                                                                                          ),
                                                                                          value: specialist.isActivated,
                                                                                          loading:
                                                                                              state
                                                                                                  .specialistAvailabilityStatus[specialist.id ??
                                                                                                      '']
                                                                                                  ?.isLoading ??
                                                                                              false,
                                                                                          onChanged: isFunctionActionAccessible()
                                                                                              ? (
                                                                                                  bool newValue,
                                                                                                ) => context
                                                                                                    .read<
                                                                                                      SpecialistsManagementCubit
                                                                                                    >()
                                                                                                    .setSpecialistActiveStatus(
                                                                                                      context: context,
                                                                                                      index: index,
                                                                                                      isActive: newValue,
                                                                                                    )
                                                                                              : null,
                                                                                        ),
                                                                                      ),
                                                                                    )
                                                                                  : kEmptyWidget,
                                                                        ),
                                                                    onPress: () => appRouter.push(
                                                                      SpecialistDetailsRoute(
                                                                        specialist:
                                                                            specialist,
                                                                        onSpecialistUpdated:
                                                                            (
                                                                              User
                                                                              specialist,
                                                                            ) => context
                                                                                .read<
                                                                                  SpecialistsManagementCubit
                                                                                >()
                                                                                .updateSpecialist(
                                                                                  specialist,
                                                                                ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  specialist.roles.any(
                                                                        (r) =>
                                                                            r.value ==
                                                                            'admin',
                                                                      )
                                                                      ? PositionedDirectional(
                                                                          start:
                                                                              25,
                                                                          top:
                                                                              -8,
                                                                          child: Container(
                                                                            padding: const EdgeInsets.all(
                                                                              5,
                                                                            ),
                                                                            decoration: const BoxDecoration(
                                                                              color: kWhiteColor,
                                                                              shape: BoxShape.circle,
                                                                              boxShadow:
                                                                                  <
                                                                                    BoxShadow
                                                                                  >[
                                                                                    BoxShadow(
                                                                                      color: kBlackColor750,
                                                                                      blurRadius: 1,
                                                                                      offset: Offset(
                                                                                        0,
                                                                                        0,
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                            ),
                                                                            child: SvgPicture.asset(
                                                                              AppStrings.crown,
                                                                              height: 15,
                                                                              width: 15,
                                                                            ),
                                                                          ),
                                                                        )
                                                                      : kEmptyWidget,
                                                                ],
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                  const SliverToBoxAdapter(
                                                    child: SizedBox(height: 70),
                                                  ),
                                                ],
                                              ),
                                            ),
                                      ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Add new specialist button
                  if (!widget.hideBottomAction &&
                      PermissionHelper.hasPermission(
                        PermissionKey.addTeamMember,
                      ))
                    SafeArea(
                      top: false,
                      child:
                          BlocBuilder<
                            SpecialistsManagementCubit,
                            SpecialistsManagementState
                          >(
                            builder:
                                (
                                  BuildContext context,
                                  SpecialistsManagementState state,
                                ) => Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 12,
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () async =>
                                          isFunctionActionAccessible()
                                          ? await appRouter.push(
                                              SpecialistEditingRoute(
                                                onSpecialistAdded:
                                                    (User? specialist) {
                                                      if (specialist != null) {
                                                        context
                                                            .read<
                                                              SpecialistsManagementCubit
                                                            >()
                                                            .addNewSpecialist(
                                                              specialist,
                                                            );
                                                      }
                                                      widget.onSpecialistAdded
                                                          ?.call();
                                                    },
                                              ),
                                            )
                                          : null,
                                      child: Text(
                                        LocaleKeys.add_new_team_member.tr(),
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
