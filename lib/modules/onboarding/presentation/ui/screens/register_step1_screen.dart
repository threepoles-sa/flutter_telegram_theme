import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';

class RegisterStep1Screen extends StatefulWidget {
  const RegisterStep1Screen({super.key});

  @override
  State<RegisterStep1Screen> createState() => RegisterStep1ScreenState();
}

class RegisterStep1ScreenState extends State<RegisterStep1Screen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode(debugLabel: 'name');
  final TextEditingController _userNameController = TextEditingController();
  final FocusNode _userNameFocusNode = FocusNode(debugLabel: 'userName');

  // FIX: Store cubit reference to prevent hot reload issues
  RegisterCubit? _cubit;

  // Event tracking
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  /// Validate step 1 form
  bool validateForm() {
    if (_formKey.currentState!.validate()) {
      return true;
    } else {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    // Track screen event
    _eventSender?.addEvent(AnalyticsEvent(_eventTags.createNewSalonNameScreen));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<RegisterCubit?>();
      if (_cubit != null) {
        _cubit!.validateStep1 = validateForm;
        _nameController.text = _cubit!.state.salonName ?? '';
        _userNameController.text = _cubit!.state.userName ?? '';
      }
    });
  }

  @override
  void dispose() {
    // FIX: Use stored reference instead of context.read()
    _cubit?.validateStep1 = null;
    _nameController.dispose();
    _nameFocusNode.dispose();
    _userNameController.dispose();
    _userNameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;

    return Padding(
      padding: kScaffoldPadding,
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            // Top content
            SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                // Page title
                StaggeredAnimationItem(
                  delay: const Duration(milliseconds: 700),
                  child: Center(
                    child: BlocBuilder<RegisterCubit, RegisterState>(
                      builder: (BuildContext context, RegisterState state) {
                        final String title =
                            state.flowType == OnboardingFlowType.newBranch
                            ? LocaleKeys.create_salon_branch.tr(
                                namedArgs: <String, String>{
                                  'organization': state.organizationName ?? '',
                                },
                              )
                            : LocaleKeys.create_new_salon_account.tr();
                        return Text(
                          title,
                          style: OnboardingStyles.headlineStyle(context),
                          textAlign: TextAlign.center,
                        );
                      },
                    ),
                  ),
                ),
                // Subtitle
                StaggeredAnimationItem(
                  delay: const Duration(milliseconds: 600),
                  child: Center(
                    child: Text(
                      LocaleKeys.create_salon_account_subtitle.tr(),
                      textAlign: TextAlign.center,
                      style: OnboardingStyles.bodyStyle(context),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),

            // Vertically centered content
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // Salon logo
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        BlocBuilder<RegisterCubit, RegisterState>(
                          buildWhen:
                              (RegisterState previous, RegisterState current) =>
                                  previous.requestStatus !=
                                      current.requestStatus ||
                                  previous.salonLogo != current.salonLogo,
                          builder: (BuildContext context, RegisterState state) {
                            final PlatformFile? salonLogo = state.salonLogo;
                            return GestureDetector(
                              onTap: () async => state.requestStatus.isLoading
                                  ? null
                                  : DeviceHelper.pickImage().then((
                                      Either<String, FilePickerResult?> value,
                                    ) {
                                      value.fold(
                                        (String error) => CustomSnackBar.error(
                                          context,
                                          message: error,
                                        ),
                                        (FilePickerResult? result) async {
                                          PlatformFile? pickedFile =
                                              result?.files.first;
                                          if (pickedFile != null) {
                                            // Skip compression on web - it uses path_provider which doesn't work
                                            final PlatformFile?
                                            compressedImage =
                                                await GetIt.I<
                                                      ImageCompressionService
                                                    >()
                                                    .compressImage(
                                                      platformFile: pickedFile,
                                                      quality: 60,
                                                    );
                                            pickedFile =
                                                compressedImage ?? pickedFile;
                                            if (context.mounted) {
                                              context
                                                  .read<RegisterCubit>()
                                                  .salonLogoChanged(pickedFile);
                                            }
                                          }
                                        },
                                      );
                                    }),
                              child: CircleAvatar(
                                radius: 60,
                                backgroundColor: OnboardingStyles.cardColor,
                                backgroundImage: salonLogo != null
                                    ? kIsWeb
                                          ? MemoryImage(salonLogo.bytes!)
                                          : Image.file(
                                              File(salonLogo.path!),
                                            ).image
                                    : null,
                                child: salonLogo == null
                                    ? const Icon(
                                        Icons.add_photo_alternate_outlined,
                                        color: OnboardingStyles.secondaryText,
                                        size: 40,
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                        // Title
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            LocaleKeys.salon_logo.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: OnboardingStyles.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Salon name
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 300),
                    child: BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.salonName != current.salonName ||
                              previous.isSalonNameValid !=
                                  current.isSalonNameValid ||
                              previous.currentFocusNode !=
                                  current.currentFocusNode,
                      builder: (BuildContext context, RegisterState state) =>
                          BorderlessTextField(
                            useOnboardingTheme: true,
                            focusNode: _nameFocusNode,
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            autoHideSuffix: true,
                            enabled: !state.requestStatus.isLoading,
                            isFocused: state.currentFocusNode == 'name',
                            errorText: LocaleKeys.please_enter_your_salon_name
                                .tr(),
                            onEditingComplete: () {
                              final OnboardingFlowType flow = context
                                  .read<RegisterCubit>()
                                  .state
                                  .flowType;
                              if (flow == OnboardingFlowType.standard) {
                                FocusScope.of(
                                  context,
                                ).requestFocus(_userNameFocusNode);
                              } else {
                                FocusScope.of(context).unfocus();
                              }
                            },
                            onFocus: () {
                              if (_nameFocusNode.hasPrimaryFocus) {
                                context
                                    .read<RegisterCubit>()
                                    .updateCurrentFocusNode('name');
                              } else {
                                context
                                    .read<RegisterCubit>()
                                    .updateCurrentFocusNode(null);
                              }
                            },
                            labelWidget: Row(
                              children: <Widget>[
                                Text(
                                  state.flowType == OnboardingFlowType.newBranch
                                      ? LocaleKeys.salon_branch_name.tr()
                                      : LocaleKeys.salon_name.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: OnboardingStyles.secondaryText,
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
                            suffixWidget: _nameController.text.isEmpty
                                ? kEmptyWidget
                                : Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        _nameController.clear();
                                        context
                                            .read<RegisterCubit>()
                                            .validateSalonName('');
                                      },
                                      child: const ClearWidget(),
                                    ),
                                  ),
                            onChanged: (String value) {
                              context.read<RegisterCubit>().validateSalonName(
                                value,
                              );
                            },
                            validator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return state.flowType ==
                                        OnboardingFlowType.newBranch
                                    ? LocaleKeys
                                          .please_enter_your_salon_branch_name
                                          .tr()
                                    : LocaleKeys.please_enter_your_salon_name
                                          .tr();
                              } else if (value.length < 3) {
                                return LocaleKeys
                                    .the_salon_name_must_be_at_least_3_characters
                                    .tr();
                              }
                              return null;
                            },
                          ),
                    ),
                  ),
                  // User name (standard flow only)
                  BlocBuilder<RegisterCubit, RegisterState>(
                    buildWhen:
                        (RegisterState previous, RegisterState current) =>
                            previous.flowType != current.flowType,
                    builder: (BuildContext context, RegisterState state) {
                      if (state.flowType != OnboardingFlowType.standard) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        children: <Widget>[
                          const SizedBox(height: 20),
                          StaggeredAnimationItem(
                            delay: const Duration(milliseconds: 200),
                            child: BlocBuilder<RegisterCubit, RegisterState>(
                              buildWhen:
                                  (
                                    RegisterState previous,
                                    RegisterState current,
                                  ) =>
                                      previous.requestStatus !=
                                          current.requestStatus ||
                                      previous.userName != current.userName ||
                                      previous.currentFocusNode !=
                                          current.currentFocusNode,
                              builder:
                                  (
                                    BuildContext context,
                                    RegisterState state,
                                  ) => BorderlessTextField(
                                    useOnboardingTheme: true,
                                    focusNode: _userNameFocusNode,
                                    controller: _userNameController,
                                    textInputAction: TextInputAction.next,
                                    autoHideSuffix: true,
                                    enabled: !state.requestStatus.isLoading,
                                    isFocused:
                                        state.currentFocusNode == 'userName',
                                    onEditingComplete: () =>
                                        FocusScope.of(context).unfocus(),
                                    onFocus: () {
                                      if (_userNameFocusNode.hasPrimaryFocus) {
                                        context
                                            .read<RegisterCubit>()
                                            .updateCurrentFocusNode('userName');
                                      } else {
                                        context
                                            .read<RegisterCubit>()
                                            .updateCurrentFocusNode(null);
                                      }
                                    },
                                    prefixWidget: const Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        end: 8,
                                      ),
                                      child: Icon(
                                        Icons.person_outline,
                                        color: OnboardingStyles.secondaryText,
                                      ),
                                    ),
                                    labelWidget: Row(
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.your_name.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color:
                                                OnboardingStyles.secondaryText,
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
                                    errorText: LocaleKeys.enter_your_name.tr(),
                                    suffixWidget:
                                        _userNameController.text.isEmpty
                                        ? kEmptyWidget
                                        : Center(
                                            child: GestureDetector(
                                              onTap: () {
                                                _userNameController.clear();
                                                context
                                                    .read<RegisterCubit>()
                                                    .userNameChanged('');
                                              },
                                              child: const ClearWidget(),
                                            ),
                                          ),
                                    onChanged: (String value) {
                                      context
                                          .read<RegisterCubit>()
                                          .userNameChanged(value);
                                    },
                                    validator: (String? v) {
                                      if (v == null || v.isEmpty) {
                                        return LocaleKeys.enter_your_name.tr();
                                      } else if (v.length < 3) {
                                        return LocaleKeys.enter_your_name.tr();
                                      }
                                      return null;
                                    },
                                  ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 150),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
