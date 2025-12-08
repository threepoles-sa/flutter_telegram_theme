import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/auth_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/switch_account/cubit/switch_account_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:shimmer/shimmer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:sharik_app_core/data/models/user_role.dart';

@RoutePage()
class SwitchAccountView extends StatefulWidget {
  const SwitchAccountView({super.key});

  @override
  State<SwitchAccountView> createState() => _SwitchAccountViewState();
}

class _SwitchAccountViewState extends State<SwitchAccountView> {
  final AppServices appServices = GetIt.I<AppServices>();
  late AuthSettings? authSettings;
  final BiometricAuthHelper biometricAuthHelper = BiometricAuthHelper();
  late UserRepository userRepository;
  late User? currentUser;

  final SizedBox verticalSpace = const SizedBox(height: 10);
  final SizedBox horizontalSpace = const SizedBox(width: 6);

  final SliverGridDelegateWithFixedCrossAxisCount gridSettings =
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 12 / 9,
      );

  @override
  void initState() {
    super.initState();
    authSettings = appServices.authSettings;
    userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: appServices.user?.id,
      salonId: appServices.salon?.id,
    );
    currentUser = appServices.user;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.appRouter;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.switch_account.tr()),
          actions: <Widget>[
            // Logout button
            // If the user is not logged in, the logout button will not be displayed.
            if (appServices.user == null)
              IconButton(
                icon: const Icon(Icons.logout, color: kRedColor),
                onPressed: () async => Future.wait(<Future<Object?>>[
                  appServices.signOut(isLogoutPermanently: true),
                  appRouter.replace(const LoginRoute()),
                ]),
              ),
          ],
        ),
        body: Padding(
          padding: kScaffoldPadding,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<SwitchAccountCubit>(
                create: (_) {
                  final SwitchAccountCubit cubit = SwitchAccountCubit(
                    userRepository,
                  );
                  cubit
                      .getUsers(expectedUserId: currentUser?.id)
                      .then(
                        (String? value) => value != null
                            ? CustomSnackBar.error(context, message: value)
                            : null,
                      );

                  return cubit;
                },
              ),
              BlocProvider<AvailableRolesCubit>.value(
                value: GetIt.I<AvailableRolesCubit>(),
              ),
            ],
            child: BlocBuilder<SwitchAccountCubit, SwitchAccountState>(
              builder: (BuildContext context, SwitchAccountState state) =>
                  state.moduleStatus.isLoading
                  ? GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: gridSettings,
                      children: List<Widget>.generate(
                        12,
                        (int index) => Container(
                          width: 100,
                          // height: 100,
                          padding: const EdgeInsets.all(16),
                          decoration: const ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              side: BorderSide(width: 1, color: kWhiteColor200),
                              borderRadius: kDefaultRadius,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              // Image & country flag
                              Shimmer.fromColors(
                                baseColor: kBlackColor,
                                highlightColor: Colors.white,
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black.withOpacity(0.04),
                                  ),
                                ),
                              ),
                              verticalSpace,

                              // Name
                              Shimmer.fromColors(
                                baseColor: kBlackColor,
                                highlightColor: Colors.white,
                                child: Container(
                                  width: 80,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.04),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                              verticalSpace,

                              // User position either is owner, supervisor or specialist
                              Shimmer.fromColors(
                                baseColor: kBlackColor,
                                highlightColor: Colors.white,
                                child: Container(
                                  width: 120,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.04),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(6),
                                    ),
                                  ),
                                ),
                              ),

                              // kVerticalSpace,
                            ],
                          ),
                        ),
                      ),
                    )
                  : ResponsiveGridListBuilder(
                      minItemWidth: 100,
                      maxItemsPerRow: kMaxItemsPerRowRGL,
                      verticalGridSpacing: kVerticalGridSpacingRGL,
                      verticalGridMargin: kVerticalGridMargin,
                      horizontalGridMargin: 0,
                      builder: (BuildContext context, List<Widget> children) =>
                          ListView(
                            physics: const BouncingScrollPhysics(),
                            children: children,
                          ),
                      gridItems: (() {
                        final AvailableRolesCubit rolesCubit =
                            GetIt.I<AvailableRolesCubit>();
                        return state.users
                            .map(
                              (User user) => GestureDetector(
                                key: ValueKey<String>(user.id ?? ''),
                                behavior: HitTestBehavior.opaque,
                                onTap: () async => state.requestStatus.isLoading
                                    ? null
                                    : AuthHelper.startAuthProcess(
                                        context: context,
                                        phoneNumber: user.phoneNumber ?? '',
                                        isPasswordExist: user.hasPassword,
                                        authSettings: authSettings,
                                        onMoveToOTP: () async {
                                          final Map<String, dynamic>? data =
                                              await context
                                                  .read<SwitchAccountCubit>()
                                                  .validateUserInfo(
                                                    context: context,
                                                    user: user,
                                                  );
                                          if (data != null) {
                                            // If validateUserInfo returns true, navigate to OTP screen.
                                            if (!context.mounted) {
                                              return false;
                                            }
                                            appRouter.push(
                                              OtpRoute(
                                                verificationPurpose:
                                                    VerificationPurpose
                                                        .switchAccount,
                                                dialCode: user.dialCode ?? '',
                                                phoneNumber:
                                                    user.phoneNumber ?? '',
                                                otp:
                                                    data['otp'] ??
                                                    data['code'] as String? ??
                                                    '',
                                                objectId:
                                                    data['object_id']
                                                        as String? ??
                                                    '',
                                              ),
                                            );
                                            return true;
                                          }

                                          return false;
                                        },
                                        onSubmitForm:
                                            (
                                              String? password,
                                              bool isViaQuickLogin,
                                            ) async {
                                              // Unregister the cubits and onInitialized object.
                                              if (GetIt.I
                                                  .isRegistered<
                                                    ReservationManagementCubit
                                                  >()) {
                                                await GetIt.I
                                                    .unregister<
                                                      ReservationManagementCubit
                                                    >();
                                              }
                                              if (GetIt.I
                                                  .isRegistered<
                                                    OnInitialized
                                                  >()) {
                                                await GetIt.I
                                                    .unregister<
                                                      OnInitialized
                                                    >();
                                              }

                                              // If the user has a password, navigate to the password screen.
                                              if (!context.mounted) {
                                                return;
                                              }
                                              await context
                                                  .read<SwitchAccountCubit>()
                                                  .login(
                                                    context: context,
                                                    user: user,
                                                    password: password ?? '',
                                                    isViaQuickLogin:
                                                        isViaQuickLogin,
                                                  );
                                            },
                                      ),
                                child: Container(
                                  width: 100,
                                  // height: 100,
                                  padding: const EdgeInsets.all(16),
                                  decoration: const ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                      side: BorderSide(
                                        width: 1,
                                        color: kWhiteColor200,
                                      ),
                                      borderRadius: kDefaultRadius,
                                    ),
                                  ),
                                  child: Column(
                                    spacing: 10,
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      // Image & country flag
                                      Stack(
                                        clipBehavior: Clip.none,
                                        fit: StackFit.loose,
                                        // alignment: Alignment.center,
                                        children: <Widget>[
                                          CircleAvatar(
                                            radius: 24,
                                            backgroundColor: kWhiteColor100,
                                            backgroundImage: user.imgUrl == null
                                                ? kPersonPlaceholder.image
                                                : CachedNetworkImageProvider(
                                                    user.imgUrl!,
                                                  ),
                                          ),

                                          // Is quick login user?
                                          if (!kIsWeb &&
                                              (authSettings
                                                      ?.isQuickLoginEnabled(
                                                        user.phoneNumber ??
                                                            AppStrings
                                                                .nullValue,
                                                      ) ??
                                                  false))
                                            Positioned(
                                              top: 0,
                                              right: 0,
                                              child: Container(
                                                width: 14,
                                                height: 14,
                                                decoration:
                                                    const ShapeDecoration(
                                                      color: kBlueColor,
                                                      shape: OvalBorder(
                                                        side: BorderSide(
                                                          width: 2,
                                                          color: kWhiteColor,
                                                        ),
                                                      ),
                                                    ),
                                              ),
                                            ),

                                          // Country flag
                                          if (!(user.nationality?.isBlank ??
                                              true))
                                            Positioned(
                                              bottom: 4,
                                              left: 0,
                                              child: Flag.fromString(
                                                user.nationality ?? '',
                                                width: 20,
                                                height: 12,
                                                fit: BoxFit.fill,
                                                borderRadius: 1,
                                              ),
                                            ),
                                        ],
                                      ),

                                      // Name
                                      Text(
                                        user.name,
                                        style: context.textTheme.titleSmall,
                                      ),

                                      // User position either is owner, supervisor or specialist
                                      Row(
                                        spacing: 6,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: (() {
                                          final UserRole? roleDef = rolesCubit
                                              .getRoleByName(user.role.value);

                                          final Color resolvedColor =
                                              kBlackColor;

                                          return <Widget>[
                                            roleDef?.icon != null
                                                ? Icon(
                                                    roleDef!.icon as IconData,
                                                    size: 20,
                                                    color: resolvedColor,
                                                  )
                                                : Image.asset(
                                                    user.role.isAdmin
                                                        ? AppStrings.ownerIcon
                                                        : (user
                                                                  .role
                                                                  .isSupervisor
                                                              ? AppStrings
                                                                    .supervisorIcon
                                                              : AppStrings
                                                                    .specialistIcon),
                                                    width: 20,
                                                    height: 20,
                                                  ),

                                            Text(
                                              roleDef?.name ??
                                                  (user.role.isAdmin
                                                      ? LocaleKeys.salon_manager
                                                            .tr()
                                                      : (user.role.isSupervisor
                                                            ? LocaleKeys
                                                                  .supervisor
                                                                  .tr()
                                                            : LocaleKeys
                                                                  .specialist
                                                                  .tr())),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: resolvedColor,
                                                  ),
                                            ),
                                          ];
                                        }()),
                                      ),

                                      // kVerticalSpace,
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .toList();
                      }()),
                    ),
            ).withPremiumOverlay(),
          ),
        ),
      ),
    );
  }
}
