import 'package:dynamic_page/models/widget_data.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// dynamic_page is intentionally not directly used here to keep this module
// independent; the app can plug-in richer renderers if available.
import 'package:salon_template/modules/whats_new/cubit/whats_new_cubit.dart';
import 'package:salon_template/modules/whats_new/cubit/whats_new_state.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';

class WhatsNewView extends StatelessWidget {
  const WhatsNewView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WhatsNewCubit()..loadWhatsNew(),
    child: BlocBuilder<WhatsNewCubit, WhatsNewState>(
      builder: (BuildContext context, WhatsNewState current) {
        final WhatsNewState state = current;

        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null) {
          Center(
            child: Text(
              state.error ?? LocaleKeys.error.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          );
        }

        if (state.widgets.isEmpty) {
          Center(
            child: Text(
              LocaleKeys.there_is_no_data.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          );
        }

        // Render dynamic widgets; if the dynamic_page package provides
        // a renderer elsewhere in the app, it can be swapped in. For now
        // we render a basic list representation to avoid runtime errors.
        return ListView.builder(
          itemCount: state.widgets.length,
          itemBuilder: (BuildContext context, int index) {
            final WidgetData widgetData = state.widgets[index];
            return ListTile(title: Text(widgetData.toString()));
          },
        );
      },
    ),
  );
}
