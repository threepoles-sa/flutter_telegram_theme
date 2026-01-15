import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

@RoutePage()
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return BlocProvider<HomeCubit>(
      create: (_) => HomeCubit()..loadHome(),
      child: Scaffold(
        appBar: AppBar(
          leading: BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (HomeState previous, HomeState current) =>
                previous.user != current.user,
            builder: (BuildContext context, HomeState state) {
              final String? avatarUrl = state.user?.imgUrl;
              return avatarUrl.isNotBlank
                  ? CircleAvatar(backgroundImage: NetworkImage(avatarUrl ?? ''))
                  : const Icon(Icons.account_circle);
            },
          ),
          title: Column(
            spacing: 6,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(LocaleKeys.hello.tr()),

              // User's name
              BlocBuilder<HomeCubit, HomeState>(
                buildWhen: (HomeState previous, HomeState current) =>
                    previous.user != current.user,
                builder: (BuildContext context, HomeState state) {
                  final String userName = state.user?.name ?? '';
                  return Text(
                    userName,
                    style: textTheme.titleMedium?.copyWith(color: kTealColor),
                  );
                },
              ),
            ],
          ),
          actions: <Widget>[
            // Notifications icon
            InkWell(
              onTap: () {
                // Handle notifications tap
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  color: theme.primaryColor,
                ),
                child: const Icon(Icons.notifications),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
