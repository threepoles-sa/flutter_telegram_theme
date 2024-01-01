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
import 'package:salon_template/modules/order_management/bloc/order_management_bloc.dart';

import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class OrderManagementView extends StatefulWidget {
  const OrderManagementView({super.key});

  @override
  State<OrderManagementView> createState() => _OrderManagementViewState();
}

class _OrderManagementViewState extends State<OrderManagementView>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider<OrderManagementBloc>(
          create: (BuildContext context) =>
              OrderManagementBloc(GetIt.I<ApiBaseHelper>()),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: <Widget>[
              // Refresh button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: BlocBuilder<OrderManagementBloc, OrderManagementState>(
                  buildWhen: (
                    OrderManagementState previous,
                    OrderManagementState current,
                  ) =>
                      previous.buttonStatus != current.buttonStatus,
                  builder: (BuildContext context, OrderManagementState state) =>
                      IndicatorButton(
                    onPressed: () {
                      context
                          .read<OrderManagementBloc>()
                          .add(const RequestData(RequestType.reloading));
                    },
                    isLoading: state.buttonStatus.isLoading,
                    text: 'get',
                  ),
                ),
              ),
              BlocBuilder<OrderManagementBloc, OrderManagementState>(
                buildWhen: (
                  OrderManagementState previous,
                  OrderManagementState current,
                ) =>
                    current.values != previous.values,
                builder: (BuildContext context, OrderManagementState state) {
                  final String? values = state.values;

                  if (state.requestStatus.isLoading ||
                      state.requestStatus.isInitializing) {
                    context
                        .read<OrderManagementBloc>()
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
