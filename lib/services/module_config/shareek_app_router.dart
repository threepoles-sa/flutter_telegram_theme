import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:module_config/module_config.dart' as mc;

/// ShareekMobile implementation of [mc.AppRouter]
/// Uses auto_route for navigation
class ShareekAppRouter extends mc.AppRouter {
  final BuildContext _context;

  ShareekAppRouter(this._context);

  @override
  Future<T?> push<T extends Object?>(String route, {Object? data}) async =>
      _context.router.pushPath(route);

  @override
  Future<T?> replace<T extends Object?>(String route, {Object? data}) async =>
      _context.router.replacePath(route);

  @override
  bool pop<T extends Object?>([T? result]) {
    _context.router.maybePop(result);
    return true;
  }
}
