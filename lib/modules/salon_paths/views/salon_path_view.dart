import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/salon_paths/cubit/salon_path_cubit.dart';
import 'package:salon_template/modules/salon_paths/cubit/salon_path_state.dart';
import 'package:salon_template/modules/salon_paths/data/salon_path_repository.dart';
import 'package:salon_template/modules/salon_paths/helper/path_validator.dart';
import 'package:salon_template/modules/salon_paths/models/salon_path_model.dart';
import 'package:salon_template/modules/salon_paths/widgets/path_input_field.dart';
import 'package:salon_template/modules/salon_paths/widgets/previous_path_item.dart';
import 'package:salon_template/services/remote_config_service.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

@RoutePage()
class SalonPathView extends StatelessWidget {
  const SalonPathView({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: kLinearGradientDecoration,
    child: Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.salon_path.tr()),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: BlocProvider<SalonPathCubit>(
            create: (_) {
              final ApiBaseHelper apiBaseHelper = GetIt.I.get<ApiBaseHelper>();
              return SalonPathCubit(
                SalonPathRepository(apiBaseHelper: apiBaseHelper),
              );
            },
            child: const SalonPathBody(),
          ),
        ),
      ),
    ),
  );
}

class SalonPathBody extends StatefulWidget {
  const SalonPathBody({super.key});

  @override
  State<SalonPathBody> createState() => _SalonPathBodyState();
}

class _SalonPathBodyState extends State<SalonPathBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String base = RemoteConfigService().getClientSiteBaseUrl();
    return BlocConsumer<SalonPathCubit, SalonPathState>(
      listenWhen: (SalonPathState previous, SalonPathState current) {
        if (previous.justSaved != current.justSaved) {
          return true;
        }
        if (previous.errorMessage != current.errorMessage) {
          return true;
        }
        return false;
      },
      listener: (BuildContext context, SalonPathState state) {
        if (state.errorMessage != null) {
          CustomSnackBar.error(context, message: state.errorMessage!);
          context.read<SalonPathCubit>().clearError();
          return;
        }

        if (state.justSaved) {
          CustomSnackBar.successful(
            context,
            message: LocaleKeys.saved_successfully.tr(),
          );
          FocusScope.of(context).unfocus();
          _formKey.currentState?.reset();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            context.read<SalonPathCubit>().acknowledgeSaved();
          });
        }
      },
      builder: (BuildContext context, SalonPathState state) {
        if (state.requestStatus.isLoading && state.data == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final SalonPath? data = state.data;
        if (data == null) {
          return const SizedBox.shrink();
        }

        final String fullUrl = '$base${data.current}';
        final String rawPrefix = base.replaceFirst(RegExp(r'^https?://'), '');
        final String urlPrefix = rawPrefix.endsWith('/')
            ? rawPrefix
            : '$rawPrefix/';
        logger.i('Previous path: ${data.previousExpiresAt}');
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: 12,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Informational row with an info icon and descriptive text
                      // Explains how salon path works and what the user can do here.
                      Row(
                        spacing: 20,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline,
                            color: kDarkGreenColor,
                            size: 30,
                          ),

                          Expanded(
                            child: Text(
                              LocaleKeys.salon_path_info.tr(),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),

                      // The input field now includes the current path card
                      // and displays the URL prefix.

                      // Conditionally show the previous path section.
                      // We require: previous value exists, an expiry date exists, and
                      // it is considered active (`isPreviousActive`) before rendering.
                      // The `PreviousPathItem` widget exposes a reuse action that calls
                      // `SalonPathCubit.reusePrevious()` when tapped.
                      if (data.previous != null &&
                          data.previousExpiresAt != null &&
                          data.isPreviousActive)
                        PreviousPathItem(
                          path: data.previous!,
                          expiresAt: data.previousExpiresAt!,
                          onReuse: () =>
                              context.read<SalonPathCubit>().reusePrevious(),
                          isLoading: state.requestStatus.isLoading,
                        ),

                      // Input field where user types a new candidate path.
                      // Behavior flags are forwarded from state so the UI displays
                      // checking/available/justSaved states accordingly.
                      PathInputField(
                        controller: _controller,
                        // Show the current path on initial display unless the
                        // user already has a candidate in progress.
                        initial: state.candidate ?? data.current,
                        checking: state.checkingAvailability,
                        available: state.available,
                        justSaved: state.justSaved,
                        validator: validateSalonPath,
                        onChanged: (String v) =>
                            context.read<SalonPathCubit>().inputChanged(v),
                        // Provide the current full URL and path so the
                        // merged widget can render the card inline.
                        currentFullUrl: fullUrl,
                        currentPath: data.current,
                        urlPrefix: urlPrefix,
                      ),

                      const Gap(16),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: IndicatorButton(
                  onPressed: () {
                    final bool valid =
                        _formKey.currentState?.validate() ?? false;
                    if (!valid) {
                      return;
                    }
                    final String candidate = state.candidate ?? '';
                    context.read<SalonPathCubit>().save(candidate.trim()).then((
                      bool success,
                    ) {
                      if (success) {
                        _controller.value = const TextEditingValue(
                          text: '',
                          selection: TextSelection.collapsed(offset: 0),
                        );
                      }
                    });
                  },
                  isLoading: state.requestStatus.isLoading,
                  text: LocaleKeys.confirm.tr(),
                  isEnabled: !state.requestStatus.isLoading,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
