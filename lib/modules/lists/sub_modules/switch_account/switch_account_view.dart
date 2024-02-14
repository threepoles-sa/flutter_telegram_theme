import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/bio_auth.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/lists/sub_modules/switch_account/cubit/switch_account_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:shimmer/shimmer.dart';

@RoutePage()
class SwitchAccountView extends StatelessWidget {
  const SwitchAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.router;
    final AppServices appServices = GetIt.I<AppServices>();
    const SizedBox verticalSpace = SizedBox(height: 10);
    const SizedBox horizontalSpace = SizedBox(width: 6);
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);
    final AuthSettings? authSettings = appServices.authSettings;
    final BiometricAuthHelper biometricAuthHelper = BiometricAuthHelper();
    final UserRepository userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: appServices.user?.id,
      salonId: appServices.salon?.id,
      isUserSpecialist: appServices.user?.isSpecialist,
    );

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
        ),
        body: Padding(
          padding: kScaffoldPadding,
          child: BlocProvider<SwitchAccountCubit>(
            create: (_) {
              final SwitchAccountCubit cubit = SwitchAccountCubit(
                UserRepository(
                  userId: appServices.user?.id,
                  salonId: appServices.salon?.id,
                  isUserSpecialist: appServices.user?.isSpecialist,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                ),
              );
              // cubit.getUsers(
              //   context: context,
              //   expectedUserId: authSettings?.userId,
              // );

              return cubit;
            },
            child: BlocBuilder<SwitchAccountCubit, SwitchAccountState>(
              builder: (BuildContext context, SwitchAccountState state) => state
                      .requestStatus.isLoading
                  ? GridView(
                      shrinkWrap: true,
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
                              )),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      itemCount: state.users.length,
                      gridDelegate: gridSettings,
                      itemBuilder: (BuildContext context, int index) {
                        final User user = state.users[index];
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            if (user.id != authSettings?.userId &&
                                (authSettings?.isQuickLoginEnable ?? false)) {
                              await biometricAuthHelper.isAuthorizedToLogin();
                            } else {
                              RequestStatus requestStatus =
                                  RequestStatus.initial;
                              final TextEditingController passwordController =
                                  TextEditingController();

                              bool isPasswordVisible = false;

                              CustomBottomSheet.show(
                                context,
                                title: LocaleKeys.change_password.tr(),
                                height: 250,
                                widget: Center(
                                  child: StatefulBuilder(
                                    builder: (BuildContext context, setState) =>
                                        Column(
                                      children: <Widget>[
                                        const Spacer(),

                                        // Password
                                        Padding(
                                          padding: itemPadding,
                                          child: BorderlessTextField(
                                            isTextObscure: !isPasswordVisible,
                                            labelWidget: RichText(
                                              text: TextSpan(
                                                text: LocaleKeys.password.tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor400,
                                                ),
                                                children: <TextSpan>[
                                                  TextSpan(
                                                    text: ' *',
                                                    style: textTheme.bodyMedium
                                                        ?.copyWith(
                                                      color: kRedColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            suffixWidget: GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  isPasswordVisible =
                                                      !isPasswordVisible;
                                                });
                                              },
                                              child: Icon(
                                                isPasswordVisible
                                                    ? Icons.visibility
                                                    : Icons.visibility_off,
                                                color: kBlackColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const Spacer(),

                                        // 7.4- Save button
                                        Padding(
                                          padding: itemPadding,
                                          child: Row(
                                            children: <Widget>[
                                              Expanded(
                                                child: IndicatorButton(
                                                  text: LocaleKeys.confirm.tr(),
                                                  onLoadingText: LocaleKeys
                                                      .saving_changes
                                                      .tr(),
                                                  isLoading:
                                                      requestStatus.isLoading,
                                                  onPressed: () {
                                                    // Validate form
                                                    if (passwordController
                                                        .text.isEmpty) {
                                                      CustomSnackBar.error(
                                                        context,
                                                        message: LocaleKeys
                                                            .please_enter_account_password
                                                            .tr(),
                                                      );
                                                    } else {
                                                      // Verify password and switch account
                                                    }
                                                  },
                                                ),
                                              ),
                                              kHorizontalSpace,

                                              // Confirm by OTP
                                              Expanded(
                                                child: ElevatedButton(
                                                  style: appTheme
                                                      .elevatedButtonTheme.style
                                                      ?.copyWith(
                                                    shape: MaterialStateProperty
                                                        .all(
                                                      RoundedRectangleBorder(
                                                        side: const BorderSide(
                                                          color: kWhiteColor300,
                                                          width: 1,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          kRadius,
                                                        ),
                                                      ),
                                                    ),
                                                    backgroundColor:
                                                        MaterialStateProperty
                                                            .all(
                                                      kWhiteColor,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    LocaleKeys.confirm_by_otp
                                                        .tr(),
                                                    textAlign: TextAlign.center,
                                                    style: appTheme
                                                        .elevatedButtonTheme
                                                        .style
                                                        ?.textStyle
                                                        ?.resolve(
                                                          MaterialState.values
                                                              .toSet(),
                                                        )
                                                        ?.copyWith(
                                                          color: kBlackColor,
                                                        ),
                                                  ),
                                                  onPressed: () {
                                                    appRouter.push(
                                                      OtpRoute(
                                                        cameFrom:
                                                            'switch_account',
                                                        phoneNumber:
                                                            user.phoneNumber ??
                                                                '0',
                                                        otp: '',
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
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
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                              user.imgUrl!),
                                    ),

                                    // Is main account
                                    if (authSettings?.userId == user.id)
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          width: 14,
                                          height: 14,
                                          decoration: const ShapeDecoration(
                                            color: kBlueColor,
                                            shape: OvalBorder(
                                              side: BorderSide(
                                                  width: 2, color: kWhiteColor),
                                            ),
                                          ),
                                        ),
                                      ),

                                    // Country flag
                                    if (!(user.nationality?.isBlank ?? true))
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
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: !user.isSpecialist
                                      ? <Widget>[
                                          Image.asset(
                                            AppStrings.ownerIcon,
                                            width: 20,
                                            height: 20,
                                          ),
                                          horizontalSpace,
                                          Text(
                                            LocaleKeys.salon_manager.tr(),
                                            style:
                                                textTheme.bodyMedium?.copyWith(
                                              color: kOrangeColor,
                                            ),
                                          ),
                                        ]
                                      : user.isSupervisor
                                          ? <Widget>[
                                              Image.asset(
                                                AppStrings.supervisorIcon,
                                                width: 20,
                                                height: 20,
                                              ),
                                              horizontalSpace,
                                              Text(
                                                LocaleKeys.supervisor.tr(),
                                                style: textTheme.bodyMedium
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
                                                LocaleKeys.specialist.tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor400,
                                                ),
                                              ),
                                            ],
                                ),

                                // kVerticalSpace,
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
