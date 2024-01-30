import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';

@RoutePage()
class SpecialistsManagementView extends StatelessWidget {
  const SpecialistsManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.appRouter;
    final AppServices appServices = GetIt.I<AppServices>();
    final User currentUser = appServices.user!;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.specialists.tr(),
          ),
        ),
        body: BlocProvider<SpecialistsManagementCubit>(
          create: (BuildContext context) => SpecialistsManagementCubit(),
          child: Stack(
            children: <Widget>[
              BlocBuilder<SpecialistsManagementCubit,
                  SpecialistsManagementState>(
                buildWhen: (
                  SpecialistsManagementState previous,
                  SpecialistsManagementState current,
                ) =>
                    previous.moduleStatus != current.moduleStatus,
                builder: (
                  BuildContext context,
                  SpecialistsManagementState state,
                ) =>
                    state.moduleStatus.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: <Widget>[
                                // Specialists title & counter
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        LocaleKeys.all_specialists.tr(),
                                        style: textTheme.titleMedium,
                                      ),
                                      Text(
                                        '(${state.specialists.length})',
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Specialists list
                                Flexible(
                                  child: BlocBuilder<SpecialistsManagementCubit,
                                      SpecialistsManagementState>(
                                    buildWhen: (
                                      SpecialistsManagementState previous,
                                      SpecialistsManagementState current,
                                    ) =>
                                        previous.specialists !=
                                        current.specialists,
                                    builder: (
                                      BuildContext context,
                                      SpecialistsManagementState state,
                                    ) =>
                                        ListView.builder(
                                      shrinkWrap: true,
                                      padding: const EdgeInsets.only(
                                        top: 16,
                                        bottom: 150,
                                      ),
                                      itemCount: state.specialists.length,
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                        final User specialist =
                                            state.specialists[index];

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6,
                                          ),
                                          child: CustomListTile(
                                            leadingHeight: 80,
                                            selectable: false,
                                            padding: EdgeInsets.zero,
                                            image: specialist.imgUrl.isBlank
                                                ? kPersonPlaceholder.image
                                                : CachedNetworkImageProvider(
                                                    specialist.imgUrl ?? '',
                                                  ),
                                            imageWidget: specialist.isSupervisor
                                                ? Container(
                                                    padding:
                                                        const EdgeInsets.all(5),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Colors.white,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Image.asset(
                                                      AppStrings.crown,
                                                    ),
                                                  )
                                                : null,
                                            title: Text(
                                              specialist.name,
                                              style: textTheme.titleMedium,
                                            ),
                                            subTitle1: Text(
                                              specialist.isSupervisor
                                                  ? LocaleKeys.supervisor.tr()
                                                  : LocaleKeys.specialist.tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                            trailing: currentUser
                                                        .isSupervisor ||
                                                    !currentUser.isSpecialist
                                                ? Switch(
                                                    value:
                                                        specialist.isActivated,
                                                    onChanged: (bool? value) => context
                                                        .read<
                                                            SpecialistsManagementCubit>()
                                                        .setSpecialistActiveStatus(
                                                          index,
                                                          value ?? false,
                                                        ),
                                                  )
                                                : null,
                                            onPress: () => appRouter.push(
                                                SpecialistDetailsRoute(
                                                  specialist: specialist,
                                                ),
                                              ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
              ),

              // Add new specialist button
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigator.of(context).pushNamed(
                      //   Routes.addSpecialistView,
                      // );
                    },
                    child: Text(
                      LocaleKeys.add_new_specialist.tr(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
