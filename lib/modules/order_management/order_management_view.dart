import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';

import '../../data/base/api_base.dart';

@RoutePage()
class OrderManagementView extends StatelessWidget {
  const OrderManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    // ApiBaseHelper apiBaseHelper = await;
    //  apiBaseHelper.get('comments').then((value) {
    //   print(value.toString());
    // });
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
}
