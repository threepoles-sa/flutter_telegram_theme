import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

@RoutePage()
class NewReservationView extends StatelessWidget {
  const NewReservationView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.adding_reservation.tr()),
          automaticallyImplyLeading: true,
        ),
        body: ListView(
          children: const <Widget>[
            Text(
              'New Reservation',
            ),
          ],
        ),
      );
}
