import 'dart:io';

import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';

@RoutePage()
class RegisterView extends StatelessWidget {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();

  RegisterView({super.key});

  Future<void> _loadSalonLogo(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      final File file = File(pickedFile.path);
      context.read<RegisterCubit>().salonLogoChanged(file);
    }
  }

  Future<void> _loadCommercialRegister(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      final File file = File(pickedFile.path);
      context.read<RegisterCubit>().commercialRegisterChanged(file);
    }
  }

  Future<void> updateAddress(BuildContext context) async {
    final List<Placemark> placemarks = <Placemark>[];

    await context.appRouter
        .push(const PlacePickerRoute())
        .then((dynamic value) {
      if (value != null) {
        (value as PlaceGeometry)
            .getPlacemark(context.languageCode)
            .then((List<Placemark> value) {
          placemarks.addAll(value);
        });
      }
    });

    if (placemarks.isNotEmpty) {
      context.read<RegisterCubit>().addressChanged(placemarks);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Scaffold(
      body: BlocProvider<RegisterCubit>(
        create: (BuildContext context) => RegisterCubit(
          UserRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          ),
        ),
        child: Padding(
          padding: kScaffoldPadding,
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: <Widget>[
                kVerticalSpace,

                // Page title
                Center(
                  child: Text(
                    LocaleKeys.create_new_account.tr(),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                // Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: RichText(
                      text: TextSpan(
                        text: LocaleKeys.join_to_more_than.tr(),
                        style: textTheme.bodyMedium
                            ?.copyWith(color: kDarkWhiteColor),
                        children: <InlineSpan>[
                          TextSpan(
                            text: ' +3700 ',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: kBlackColor,
                            ),
                          ),
                          TextSpan(
                            text: LocaleKeys.trusted_salons_in_sharik.tr(),
                            style: textTheme.bodyMedium
                                ?.copyWith(color: kDarkWhiteColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Salon logo
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    children: <Widget>[
                      BlocBuilder<RegisterCubit, RegisterState>(
                        builder: (BuildContext context, RegisterState state) =>
                            GestureDetector(
                          onTap: () => _loadSalonLogo(context),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: kLighterGrayColor,
                            backgroundImage: state.salonLogo != null
                                ? FileImage(state.salonLogo!)
                                : null,
                            child: state.salonLogo == null
                                ? const Icon(
                                    Icons.add_a_photo,
                                    color: kLightGrayColor,
                                  )
                                : null,
                          ),
                        ),
                      ),

                      // Title
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          LocaleKeys.salon_logo.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kLightGrayColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Salon name
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: BorderlessTextField(
                    focusNode: _nameFocusNode,
                    controller: _nameController,
                    labelWidget: Row(
                      children: <Widget>[
                        Text(
                          LocaleKeys.salon_name.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kDarkWhiteColor,
                          ),
                        ),
                        Text(
                          ' *',
                          style: textTheme.bodyLarge?.copyWith(
                            color: kRedColor,
                          ),
                        ),
                      ],
                    ),
                    suffixWidget: Center(
                      child: _nameFocusNode.hasFocus &&
                              _nameController.text.isNotEmpty
                          ? GestureDetector(
                              onTap: () => _phoneController.clear(),
                              child: const ClearWidget(),
                            )
                          : kEmptyIcon,
                    ),
                    onChanged: (String value) =>
                        context.read<RegisterCubit>().updateSalonName(value),
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return LocaleKeys.please_enter_your_salon_name.tr();
                      }
                      return null;
                    },
                  ),
                ),

                // Phone number
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: BlocBuilder<RegisterCubit, RegisterState>(
                    builder: (BuildContext context, RegisterState state) =>
                        Directionality(
                      textDirection: TextDirection.ltr,
                      child: BorderlessTextField(
                        focusNode: _phoneFocusNode,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 9,
                        inputFormatters: kPhoneNumberFormatter,
                        labelWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Red asterisk
                            const Text(
                              '* ',
                              style: TextStyle(
                                color: kRedColor,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              LocaleKeys.phone_number.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor,
                              ),
                            ),
                          ],
                        ),
                        prefixWidget: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                          child: IntrinsicHeight(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Padding(
                                  padding: EdgeInsets.only(left: 6.0),
                                  child: Flag.fromString(
                                    'SA',
                                    height: 16,
                                    width: 24,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: Text(
                                    '+966',
                                    style: textTheme.labelLarge?.copyWith(
                                      color: kBlackColor,
                                    ),
                                  ),
                                ),
                                const VerticalDivider(
                                  width: 3,
                                  endIndent: 0,
                                  indent: 8,
                                  color: kBlackColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                        suffixWidget: Center(
                          child: _phoneFocusNode.hasFocus &&
                                  _phoneController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: () => _phoneController.clear(),
                                  child: const ClearWidget(),
                                )
                              : kEmptyIcon,
                        ),
                        onChanged: (String value) =>
                            context.read<RegisterCubit>().validatePhoneNumber(
                                  '966$value',
                                ),
                        validator: (String? value) {
                          if (value == null ||
                              value.isEmpty ||
                              value.length < 9) {
                            return LocaleKeys
                                .you_must_enter_the_phone_number_correctly
                                .tr();
                          }
                          return null;
                        },
                      ),
                    ),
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
