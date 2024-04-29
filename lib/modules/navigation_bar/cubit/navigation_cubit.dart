import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';

part 'navigation_state.dart';

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit()
      : super(
          const NavigationState(
            currentPage: 0,
          ),
        );

  void changePage(int page) {
    emit(state.copyWith(currentPage: page));
  }

  void updateSpecialistSetupStatus(bool status) {
    emit(state.copyWith(isSpecialistsCompleted: status));
  }

  void updateServicesSetupStatus(bool status) {
    emit(state.copyWith(isServicesCompleted: status));
  }

  void updateOpeningHoursSetupStatus(bool status) {
    emit(state.copyWith(isWorkingHoursCompleted: status));
  }

  bool onPop({
    required BuildContext context,
    required int page,
  }) {
    final StackRouter appRouter = context.appRouter;
    logger.i('isRoot: ${appRouter.canNavigateBack}');

    if (appRouter.canPop()) {
      appRouter.maybePop();
      changePage(AutoTabsRouter.of(context).activeIndex);
    } else {
      if (context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) async {
            CustomBottomSheet.show(
              context,
              title: LocaleKeys.exit_app.tr(),
              height: 200,
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    LocaleKeys.do_want_really_exit.tr(),
                    style: context.appTheme.textTheme.titleLarge,
                    maxLines: 3,
                  ),
                  const Spacer(),
                  Flexible(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Expanded(
                          child: ElevatedButton(
                            style: context.appTheme.elevatedButtonTheme.style
                                ?.copyWith(
                              backgroundColor: MaterialStateProperty.all<Color>(
                                kRedColor,
                              ),
                              foregroundColor: MaterialStateProperty.all<Color>(
                                kWhiteColor,
                              ),
                            ),
                            onPressed: () {
                              appRouter.maybePop();

                              SystemChannels.platform
                                  .invokeMethod('SystemNavigator.pop');
                            },
                            child: Text(LocaleKeys.yes_exit.tr()),
                          ),
                        ),
                        kHorizontalSpace,
                        Expanded(
                          child: ElevatedButton(
                            style: kElevatedOutlinedButtonTheme,
                            onPressed: () => appRouter.maybePop(),
                            child: Text(LocaleKeys.back.tr()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }
    }

    return state.currentPage != 0;
  }
}
