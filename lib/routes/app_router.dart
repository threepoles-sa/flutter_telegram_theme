import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../widgets/summary_card.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.root:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.next);
                  },
                  child: SummaryCard(
                    title: 35000.toString(),
                    description: 'Total income',
                    icon: const Icon(
                      FontAwesomeIcons.sackDollar,
                    ),
                  ),
                ),
              ),
            );
          },
        );

      case AppRoutes.next:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) {
            return const Scaffold(
              backgroundColor: Colors.cyan,
              body: Center(child: Text('Next')),
            );
          },
        );

      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (BuildContext context) {
            return const Scaffold(
              backgroundColor: Colors.white,
              body: Center(child: Text('Empty')),
            );
          },
        );
    }
  }
}
