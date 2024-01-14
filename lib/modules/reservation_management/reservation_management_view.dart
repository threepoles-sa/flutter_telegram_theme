import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/bloc/reservation_management_bloc.dart';

import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class ReservationManagementView extends StatefulWidget {
  const ReservationManagementView({super.key});

  @override
  State<ReservationManagementView> createState() =>
      _ReservationManagementViewState();
}

class _ReservationManagementViewState extends State<ReservationManagementView>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider<ReservationManagementBloc>(
          create: (BuildContext context) =>
              ReservationManagementBloc(GetIt.I<ApiBaseHelper>()),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: <Widget>[
              // Refresh button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: BlocBuilder<ReservationManagementBloc,
                    ReservationManagementState>(
                  buildWhen: (
                    ReservationManagementState previous,
                    ReservationManagementState current,
                  ) =>
                      previous.buttonStatus != current.buttonStatus,
                  builder: (BuildContext context,
                          ReservationManagementState state) =>
                      IndicatorButton(
                    onPressed: () {
                      context
                          .read<ReservationManagementBloc>()
                          .add(const RequestData(RequestType.reloading));
                    },
                    isLoading: state.buttonStatus.isLoading,
                    text: 'get',
                  ),
                ),
              ),
              BlocBuilder<ReservationManagementBloc,
                  ReservationManagementState>(
                buildWhen: (
                  ReservationManagementState previous,
                  ReservationManagementState current,
                ) =>
                    current.values != previous.values,
                builder:
                    (BuildContext context, ReservationManagementState state) {
                  final String? values = state.values;

                  if (state.requestStatus.isLoading ||
                      state.requestStatus.isInitializing) {
                    context
                        .read<ReservationManagementBloc>()
                        .add(const RequestData(RequestType.initial));

                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (values != null) {
                    return Center(
                      child: Text(
                        values.toString(),
                        style: textTheme.bodyMedium,
                      ),
                    );
                  } else {
                    return Center(
                      child: Text(
                        LocaleKeys.not_exist.tr(),
                        style: textTheme.titleMedium,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
