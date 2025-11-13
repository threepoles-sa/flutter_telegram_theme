import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_whatsapp/in_app_whatsapp.dart';
import 'package:nested/nested.dart';

import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/routes/app_router.dart';

/// ShareekWhats - WhatsApp Business Integration
/// Main view displaying the list of WhatsApp chats.
@RoutePage()
class ShareekWhatsView extends StatelessWidget {
  const ShareekWhatsView({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <SingleChildWidget>[
      BlocProvider<ChatListBloc>(
        create: (_) => GetIt.I<ChatListBloc>()..add(LoadChats()),
      ),
      BlocProvider<BotBloc>(create: (_) => GetIt.I<BotBloc>()),
      BlocProvider<ChatBloc>(create: (_) => GetIt.I<ChatBloc>()),
    ],
    child: const _ShareekWhatsBody(),
  );
}

class _ShareekWhatsBody extends StatelessWidget {
  const _ShareekWhatsBody();

  @override
  Widget build(BuildContext context) => ChatListPage(
    extraActions: <Widget>[
      BlocBuilder<BotBloc, BotState>(
        builder: (BuildContext context, BotState state) {
          if (state is BotInitialized && state.isActive) {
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