import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_whatsapp/in_app_whatsapp.dart';
import 'package:nested/nested.dart';

import 'package:salon_template/data/extensions/build_context_x.dart';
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
        BlocProvider<ChatListCubit>(
          create: (_) => GetIt.I<ChatListCubit>()..loadChats(),
        ),
        BlocProvider<BotCubit>(
          create: (_) => GetIt.I<BotCubit>()..initializeBot(const BotConfig()),
        ),
        BlocProvider<ChatCubit>(create: (_) => GetIt.I<ChatCubit>()),
      ],
      child: const _ShareekWhatsBody(),
    );
  }
}

class _ShareekWhatsBody extends StatelessWidget {
  const _ShareekWhatsBody();

  @override
  Widget build(BuildContext context) => ChatListView(
    extraActions: <Widget>[
      BlocBuilder<BotCubit, BotState>(
        builder: (BuildContext context, BotState state) {
          if (state.isActive) {
            return IconButton(
              icon: const Icon(Icons.circle, color: Colors.green, size: 16),
              onPressed: () {},
              tooltip: 'Bot is running',
            );
          }
          return IconButton(
            icon: const Icon(Icons.circle, color: Colors.red, size: 16),
            onPressed: () =>
                context.appRouter.push(const ShareekWhatsConfigRoute()),
            tooltip: 'Bot is not running',
          );
        },
      ),
      IconButton(
        icon: const Icon(Icons.settings),
        onPressed: () =>
            context.appRouter.push(const ShareekWhatsConfigRoute()),
      ),
    ],
  );
}
