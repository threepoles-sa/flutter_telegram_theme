import 'package:flutter/material.dart';
import 'package:salon_template/data/base/api_base.dart';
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
                    child: FutureBuilder(
                      future: ApiBaseHelper.instance().then((value) async => await value.get('comments')),
                      builder: (BuildContext context,
                          AsyncSnapshot<dynamic> snapshot) {
                        if (snapshot.hasData) {
                          return Text(snapshot.data.toString());
                        } else {
                          return const Text('Null');
                        }
                      },
                    )),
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
