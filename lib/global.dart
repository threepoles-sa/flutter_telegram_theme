import 'package:package_info_plus/package_info_plus.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';

// declare your route as a global variable
AppRouter globalAppRouter = AppRouter();

Flavor flavor = Flavor.dev;
PackageInfo? packageInfo;