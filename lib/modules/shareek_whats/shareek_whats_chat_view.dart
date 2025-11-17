import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_whatsapp/in_app_whatsapp.dart';

/// ShareekWhats Chat Detail View
/// Displays messages in a specific chat and allows sending new messages.
@RoutePage()
class ShareekWhatsChatView extends StatefulWidget {
  final String chatId;

  const ShareekWhatsChatView({
    @PathParam('chatId') required this.chatId,
    super.key,
  });

  @override
  State<ShareekWhatsChatView> createState() => _ShareekWhatsChatViewState();
}

class _ShareekWhatsChatViewState extends State<ShareekWhatsChatView> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => GetIt.I<ChatCubit>(),
    child: ChatView(
      chat: Chat(
        id: widget.chatId,
        name: 'Chat',
        lastActivityAt: DateTime.now(),
      ),
    ),
  );
}
