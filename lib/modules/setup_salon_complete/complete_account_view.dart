import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/commercial_register_picker.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/location_section.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/logo_picker.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/password_section.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/referral_code_field.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/salon_name_field.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/user_name_field.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/submit_button.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/widgets/invitation_code_section.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class CompleteAccountView extends StatefulWidget {
  const CompleteAccountView({super.key});

  @override
  State<CompleteAccountView> createState() => _CompleteAccountViewState();
}

class _CompleteAccountViewState extends State<CompleteAccountView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final TextEditingController _salonNameController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();
  final TextEditingController _commercialRegisterNameController =
      TextEditingController();
  bool _controllersInitialized = false;

  @override
  void dispose() {
    _salonNameController.dispose();
    _userNameController.dispose();
    _referralCodeController.dispose();
    _commercialRegisterNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.appTheme.textTheme;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.complete_salon_profile.tr()),
          actions: <Widget>[
            IconButton(
              tooltip: LocaleKeys.sign_out.tr(),
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final TextTheme textTheme = Theme.of(context).textTheme;
                CustomBottomSheet.show(
                  context.router.root.navigatorKey.currentContext ?? context,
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
                                  context.router.root.maybePop();
                                  final BaseViewCubit? baseViewCubit =
                                      GetIt.I.isRegistered<BaseViewCubit>()
                                      ? GetIt.I<BaseViewCubit>()
                                      : null;
                                  baseViewCubit?.setSuppressExitConfirmation(
                                    true,
                                  );
                                  try {
                                    await appServices.signOut();
                                  } finally {
                                    try {
                                      await OneSignalService.logoutUser();
                                    } catch (_) {}
                                  }
                                  if (!context.mounted) return;
                                  // if (context.mounted) {
                                  //     await appRouter.replaceAll(
                                  //       <PageRouteInfo<dynamic>>[
                                  //         const LoginRoute(),
                                  //       ],
                                  //     );
                                  //   } else {}
                                  //   baseViewCubit?.setSuppressExitConfirmation(
                                  //     false,
                                  //   );
                                },
                                child: Text(LocaleKeys.sign_out.tr()),
                              ),
                            ),
                            kHorizontalSpace,
                            Expanded(
                              child: ElevatedButton(
                                style: kElevatedOutlinedButtonTheme,
                                onPressed: () => context.router.root.maybePop(),
                                child: Text(LocaleKeys.cancel.tr()),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        body: BlocProvider<CompleteAccountCubit>(
          create: (_) {
            final ApiBaseHelper api = GetIt.I<ApiBaseHelper>();
            final AppServices app = GetIt.I<AppServices>();
            final CompleteAccountCubit cubit = CompleteAccountCubit(
              UserRepository(
                apiBaseHelper: api,
                salonId: app.salon?.id ?? '',
                userId: app.user?.id ?? '',
              ),
            );
            return cubit;
          },
          child: BlocConsumer<CompleteAccountCubit, CompleteAccountState>(
            listenWhen: (CompleteAccountState p, CompleteAccountState c) =>
                p.status != c.status,
            listener: (BuildContext context, CompleteAccountState state) {
              if (state.status.isFailure && state.error?.isNotEmpty == true) {
                CustomSnackBar.error(context, message: state.error!);
              }
              if (state.status.isSuccess) {
                CustomSnackBar.successful(
                  context,
                  message: LocaleKeys.salon_profile_completed_successfully.tr(),
                );

                context.replaceRoute(NavigationBarRoute());
              }
            },
            buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
                p.salon != c.salon || p.user != c.user || p.status != c.status,
            builder: (BuildContext context, CompleteAccountState state) {
              if (!_controllersInitialized &&
                  (state.salon != null || state.user != null)) {
                _salonNameController.text = state.salonName ?? '';
                _userNameController.text = state.user?.name ?? '';
                // sync cubit state so validation and submit work
                context.read<CompleteAccountCubit>().setUserName(
                  _userNameController.text,
                );
                _controllersInitialized = true;
              }
              return SafeArea(
                child: Padding(
                  padding: kScaffoldPadding,
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        spacing: 20,
                        children: <Widget>[
                          const SizedBox(height: 40),
                          const LogoPicker(),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              LocaleKeys.salon_logo.tr(),
                              style: textTheme.titleMedium,
                            ),
                          ),
                          // owner/user name field
                          UserNameField(controller: _userNameController),
                          SalonNameField(controller: _salonNameController),
                          const LocationSection(),
                          CommercialRegisterPicker(
                            controller: _commercialRegisterNameController,
                          ),
                          const PasswordSection(),
                          InvitationCodeSection(
                            child: ReferralCodeField(
                              controller: _referralCodeController,
                            ),
                          ),
                          SubmitButton(
                            formKey: _formKey,
                            onValidationFailed: () {
                              setState(() {
                                _autovalidateMode =
                                    AutovalidateMode.onUserInteraction;
                              });
                            },
                          ),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ).webMax(),
      ),
    );
  }
}
