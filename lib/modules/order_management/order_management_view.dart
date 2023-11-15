import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/global.dart';

import '../../data/base/api_base.dart';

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
    // ApiBaseHelper apiBaseHelper = await;
    //  apiBaseHelper.get('comments').then((value) {
    //   print(value.toString());
    // });
    logger.i('build OrderManagementView');
    return ListView(
      children: [
        // Image.asset('assets/images/person_placeholder.png'),
        FutureBuilder(
            future: ApiBaseHelper.instance(),
            builder: ((context, value) {
              if (value.data != null) {
                final apiResponse = value.data?.get('comments');

                return FutureBuilder(
                    future: apiResponse,
                    builder: ((context, value) {
                      return Center(
                        child: Text(
                          value.data.toString(),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      );
                    }));
              } else {
                return const Center(
                  child: Text('NULL'),
                );
              }
            })),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
