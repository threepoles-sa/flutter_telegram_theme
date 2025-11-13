import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_whatsapp/in_app_whatsapp.dart';
import 'package:nested/nested.dart';

/// ShareekWhats Bot Configuration View
/// Allows configuring the WhatsApp bot with token, webhook URL, and API URL.
@RoutePage()
class ShareekWhatsConfigView extends StatefulWidget {
  const ShareekWhatsConfigView({super.key});

  @override
  State<ShareekWhatsConfigView> createState() => _ShareekWhatsConfigViewState();
}

class _ShareekWhatsConfigViewState extends State<ShareekWhatsConfigView> {
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<BotBloc>(create: (_) => GetIt.I<BotBloc>()),
        BlocProvider<ChatBloc>(create: (_) => GetIt.I<ChatBloc>()),
      ],
      child: const BotConfigPage(),
    );
}
