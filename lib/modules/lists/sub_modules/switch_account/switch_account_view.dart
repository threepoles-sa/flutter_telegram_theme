import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/on_initialized.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/auth_helper.dart';
import 'package:salon_template/helper/bio_auth.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/lists/sub_modules/switch_account/cubit/switch_account_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:shimmer/shimmer.dart';

@RoutePage()
class SwitchAccountView extends StatelessWidget {
  const SwitchAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.appRouter;
    final AppServices appServices = GetIt.I<AppServices>();
    const SizedBox verticalSpace = SizedBox(height: 10);
    const SizedBox horizontalSpace = SizedBox(width: 6);
    final AuthSettings? authSettings = appServices.authSettings;
    final BiometricAuthHelper biometricAuthHelper = BiometricAuthHelper();
    final UserRepository userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: appServices.user?.id,
      salonId: appServices.salon?.id,
    );
    final User? currentUser = appServices.user;

    const SliverGridDelegateWithFixedCrossAxisCount gridSettings =
        SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 12 / 9,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.switch_account.tr(),
          ),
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
          child: BlocProvider<SwitchAccountCubit>(
            create: (_) {
              final SwitchAccountCubit cubit =
                  SwitchAccountCubit(userRepository);
              cubit
                  .getUsers(
                    expectedUserId: currentUser?.id,
                  )
                  .then(
                    (String? value) => value != null
                        ? CustomSnackBar.error(
                            context,
                            message: value,
                          )
                        : null,
                  );

              return cubit;
            },
            child: BlocBuilder<SwitchAccountCubit, SwitchAccountState>(
              builder: (BuildContext context, SwitchAccountState state) => state
                      .moduleStatus.isLoading
                  ? GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: gridSettings,
                      children: List<Widget>.generate(
                        6,
                        (int index) => Container(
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
                                    color: Colors.black.withOpacity(
                                      0.04,
                                    ),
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
                                    color: Colors.black.withOpacity(
                                      0.04,
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(
                                        6,
                                      ),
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
                                    color: Colors.black.withOpacity(
                                      0.04,
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(
                                        6,
                                      ),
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
                      minItemWidth: kMinItemWidthRGL,
                      maxItemsPerRow: kMaxItemsPerRowRGL,
                      verticalGridSpacing: kVerticalGridSpacingRGL + 10,
                      verticalGridMargin: kVerticalGridMargin,
                      horizontalGridMargin: 5,
                      builder: (
                        BuildContext context,
                        List<Widget> children,
                      ) =>
                          ListView(
                            physics: const BouncingScrollPhysics(),
                            children: children,
                          ),
                      gridItems: state.users
                          .map((User user) => GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async => AuthHelper.startAuthProcess(
                                  context: context,
                                  phoneNumber: user.phoneNumber ?? '',
                                  isUserOwner: user.role.isAdmin,
                                  isPasswordExist: user.hasPassword,
                                  authSettings: authSettings,
                                  onMoveToOTP: () async {
                                    final String? otpCode = await context
                                        .read<SwitchAccountCubit>()
                                        .validateUserInfo(
                                          context: context,
                                          user: user,
                                        );
                                    if (otpCode != null) {
                                      // If validateUserInfo returns true, navigate to OTP screen.
                                      if (!context.mounted) {
                                        return;
                                      }
                                      appRouter.push(
                                        OtpRoute(
                                          userRole: user.role,
                                          verificationPurpose:
                                              VerificationPurpose.switchAccount,
                                          phoneNumber: user.phoneNumber ?? '',
                                          otp: otpCode,
                                        ),
                                      );
                                    }
                                  },
                                  onSubmitForm: (String? password,
                                      bool isViaQuickLogin) async {
                                    // Unregister the cubits and onInitialized object.
                                    if (GetIt.I.isRegistered<
                                        ReservationManagementCubit>()) {
                                      await GetIt.I.unregister<
                                          ReservationManagementCubit>();
                                    }
                                    if (GetIt.I.isRegistered<OnInitialized>()) {
                                      await GetIt.I.unregister<OnInitialized>();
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
                                          isViaQuickLogin: isViaQuickLogin,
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
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      // Image & country flag
                                      Stack(
                                        alignment: Alignment.center,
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
                                          if (authSettings?.isQuickLoginEnabled(
                                                user.phoneNumber ??
                                                    AppStrings.nullValue,
                                                user.role.isAdmin,
                                              ) ??
                                              false)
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
                                      verticalSpace,

                                      // Name
                                      Text(
                                        user.name,
                                        style: context.textTheme.titleSmall
                                            ?.copyWith(color: kGrayColor),
                                      ),
                                      verticalSpace,

                                      // User position either is owner, supervisor or specialist
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: user.role.isAdmin
                                            ? <Widget>[
                                                Image.asset(
                                                  AppStrings.ownerIcon,
                                                  width: 20,
                                                  height: 20,
                                                ),
                                                horizontalSpace,
                                                Text(
                                                  LocaleKeys.salon_manager.tr(),
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                    color: kOrangeColor,
                                                  ),
                                                ),
                                              ]
                                            : user.role.isSupervisor
                                                ? <Widget>[
                                                    Image.asset(
                                                      AppStrings.supervisorIcon,
                                                      width: 20,
                                                      height: 20,
                                                    ),
                                                    horizontalSpace,
                                                    Text(
                                                      LocaleKeys.supervisor
                                                          .tr(),
                                                      style: textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                        color: kRedColor,
                                                      ),
                                                    ),
                                                  ]
                                                : <Widget>[
                                                    Image.asset(
                                                      AppStrings.specialistIcon,
                                                      width: 20,
                                                      height: 20,
                                                    ),
                                                    horizontalSpace,
                                                    Text(
                                                      LocaleKeys.specialist
                                                          .tr(),
                                                      style: textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor400,
                                                      ),
                                                    ),
                                                  ],
                                      ),

                                      // kVerticalSpace,
                                    ],
                                  ),
                                ),
                              ))
                          .toList()),
            ),
          ),
        ),
      ),
    );
  }
}
