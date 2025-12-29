import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_whatsapp/in_app_whatsapp.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:nested/nested.dart';

import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/shareek_whats/di/shareek_whats_locator.dart';
import 'package:salon_template/routes/app_router.dart';

/// ShareekWhats - WhatsApp Business Integration
/// Main view displaying the list of WhatsApp chats.
@RoutePage()
class ShareekWhatsView extends StatefulWidget {
  const ShareekWhatsView({super.key});

  @override
  State<ShareekWhatsView> createState() => _ShareekWhatsViewState();
}

class _ShareekWhatsViewState extends State<ShareekWhatsView> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      // Initialize ModuleConfig with context on first build and wait
      // for the module's DI to complete before continuing.
      ShareekWhatsLocator.configureDependencies(
            globalAppRouter.navigatorKey.currentContext ?? context,
          )
          .then((_) {
            if (mounted) {
              setState(() {
                _isInitialized = true;
              });
            }
          })
          .catchError((e, s) {
            // Log and still allow the UI to render so the app doesn't hang.
            // If DI failed, GetIt lookups will still error — that's intended
            // so the developer can see the root cause during testing.
            // Consider showing an error UI here if you prefer.
            // ignore: avoid_print
            print('ShareekWhats DI configuration failed: $e');
            if (mounted) {
              setState(() {
                _isInitialized = true;
              });
            }
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        // GetIt.I.isRegistered<ChatListCubit>() &&
        //         !GetIt.I<ChatListCubit>().isClosed
        //     ? BlocProvider<ChatListCubit>(
        //         create: (_) => GetIt.I<ChatListCubit>(),
        //       )
        //     : BlocProvider<ChatListCubit>.value(
        //         value: GetIt.I<ChatListCubit>(),
        //       ),

        // GetIt.I.isRegistered<BotCubit>() && !GetIt.I<BotCubit>().isClosed
        //     ? BlocProvider<BotCubit>(create: (_) => GetIt.I<BotCubit>())
        //     : BlocProvider<BotCubit>.value(value: GetIt.I<BotCubit>()),

        // GetIt.I.isRegistered<ChatCubit>() && !GetIt.I<ChatCubit>().isClosed
        //     ? BlocProvider<ChatCubit>(create: (_) => GetIt.I<ChatCubit>())
        //     : BlocProvider<ChatCubit>.value(value: GetIt.I<ChatCubit>()),
        BlocProvider<ChatListCubit>.value(value: GetIt.I<ChatListCubit>()),
        BlocProvider<BotCubit>.value(value: GetIt.I<BotCubit>()),
        BlocProvider<ChatCubit>.value(value: GetIt.I<ChatCubit>()),
      ],
      child: const _ShareekWhatsBody(),
    );
  }
}

class _ShareekWhatsBody extends StatelessWidget {
  const _ShareekWhatsBody();

  @override
  Widget build(BuildContext context) => ChatListView(
    title: LocaleKeys.shareek_whats.tr(),
    extraActions: <Widget>[
      BlocBuilder<BotCubit, BotState>(
        builder: (BuildContext context, BotState state) => state.isInitializing
            ? LoadingAnimationWidget.staggeredDotsWave(
                color: context.appTheme.primaryColor,
                size: 30,
              )
            : state.isActive
            ? IconButton(
                icon: const Icon(Icons.circle, color: Colors.green, size: 16),
                onPressed: () {},
                tooltip: 'Bot is running',
              )
            : IconButton(
                icon: const Icon(Icons.circle, color: Colors.red, size: 16),
                onPressed: () =>
                    context.appRouter.push(const ShareekWhatsConfigRoute()),
                tooltip: 'Bot is not running',
              ),
      ),
      IconButton(
        icon: const Icon(Icons.settings),
        onPressed: () =>
            context.appRouter.push(const ShareekWhatsConfigRoute()),
      ),
    ],
  );
}
