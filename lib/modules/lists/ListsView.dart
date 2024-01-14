import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@RoutePage()
class ListsView extends StatelessWidget {
  const ListsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lists'),
      ),
      body: const Center(
        child: Text('Lists'),
      ),
    );
  }
}
