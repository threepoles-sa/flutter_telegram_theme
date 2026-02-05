import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_view_body.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

@RoutePage()
class AppearanceView extends StatelessWidget {
  const AppearanceView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<AppearanceCubit>(
    create: (BuildContext context) =>
        AppearanceCubit(AppearanceRepository())..init(),
    child: Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.appearance.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: BlocConsumer<AppearanceCubit, AppearanceState>(
          listenWhen: (AppearanceState previous, AppearanceState current) =>
              previous.saveStatus != current.saveStatus,
          listener: (BuildContext context, AppearanceState state) {
            if (state.saveStatus == RequestStatus.success) {
              CustomSnackBar.successful(
                context,
                message: LocaleKeys.saved_successfully.tr(),
              );
            } else if (state.saveStatus == RequestStatus.failure) {
              CustomSnackBar.error(
                context,
                message:
                    state.errorMessage ?? LocaleKeys.something_went_wrong.tr(),
              );
            }
          },
          builder: (BuildContext context, AppearanceState state) {
            if (state.requestStatus == RequestStatus.failure &&
                state.settings.themeColor == null &&
                state.settings.galleryImages.isEmpty) {
              return ErrorStateWidget(
                errorMessage: state.errorMessage,
                onRetry: () => context.read<AppearanceCubit>().init(),
              );
            }

            final bool isLoading = state.requestStatus == RequestStatus.loading;

            return Skeletonizer(
              enabled: isLoading,
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: AppearanceViewBody(
                          settings: isLoading
                              ? AppearanceSettings.mock()
                              : state.settings,
                        ),
                      ),
                    ),

                    // Save Button (Fixed at bottom)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: IndicatorButton(
                        onPressed: () =>
                            context.read<AppearanceCubit>().saveChanges(),
                        isLoading: state.saveStatus == RequestStatus.loading,
                        text: LocaleKeys.save.tr(),
                        isEnabled: state.hasChanges,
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
