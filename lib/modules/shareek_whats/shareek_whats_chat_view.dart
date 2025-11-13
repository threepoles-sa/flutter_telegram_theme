import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:in_app_whatsapp/in_app_whatsapp.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// ShareekWhats Chat Detail View
/// Displays messages in a specific chat and allows sending new messages.
@RoutePage()
class ShareekWhatsChatView extends StatefulWidget {
  final String chatId;

  const ShareekWhatsChatView({
    super.key,
    @PathParam('chatId') required this.chatId,
  });

  @override
  State<ShareekWhatsChatView> createState() => _ShareekWhatsChatViewState();
}

class _ShareekWhatsChatViewState extends State<ShareekWhatsChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <SingleChildWidget>[
      BlocProvider<ChatBloc>(
        create: (_) => GetIt.I<ChatBloc>()..add(LoadMessages(widget.chatId)),
      ),
      BlocProvider<BotBloc>(create: (_) => GetIt.I<BotBloc>()),
    ],
    child: _buildBody(context),
  );

  Widget _buildBody(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.chatId)),
        body: Column(
          children: <Widget>[
            // Messages list
            Expanded(
              child: BlocConsumer<ChatBloc, ChatState>(
                listener: (BuildContext context, ChatState state) {
                  if (state is ChatLoaded || state is MessageSent) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _scrollToBottom();
                    });
                  }

                  if (state is MessageSendError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                builder: (BuildContext context, ChatState state) {
                  if (state is ChatLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is ChatError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.message,
                            style: textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  List<Message> messages = <Message>[];
                  if (state is ChatLoaded) {
                    messages = state.messages;
                  } else if (state is MessageSending ||
                      state is MessageSent ||
                      state is MessageSendError) {
                    messages = (state as dynamic).messages as List<Message>;
                  }

                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 80,
                            color: kPrimaryColor.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            LocaleKeys.no_messages.tr(),
                            style: textTheme.titleMedium?.copyWith(
                              color: kBlackColor500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (BuildContext context, int index) =>
                        _MessageBubble(message: messages[index]),
                  );
                },
              ),
            ),

            // Message input
            _buildMessageInput(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, -2),
        ),
      ],
    ),
    child: SafeArea(
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: LocaleKeys.type_message.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: kBlackColor600,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(context),
            ),
          ),
          const SizedBox(width: 8),
          BlocBuilder<ChatBloc, ChatState>(
            builder: (BuildContext context, ChatState state) {
              final bool isSending = state is MessageSending;

              return IconButton(
                onPressed: isSending ? null : () => _sendMessage(context),
                icon: isSending
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                style: IconButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: kBlackColor700,
                ),
              );
            },
          ),
        ],
      ),
    ),
  );

  void _sendMessage(BuildContext context) {
    final String text = _messageController.text.trim();
    if (text.isEmpty) return;

    context.read<ChatBloc>().add(
      SendTextMessage(chatId: widget.chatId, content: text),
    );

    _messageController.clear();
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    // Check message direction - adjust based on actual Message model properties
    // This is a placeholder - the actual property might be different
    final bool isOutgoing = message.type == MessageType.text; // Temporary logic

    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isOutgoing ? kPrimaryColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              message.content,
              style: textTheme.bodyMedium?.copyWith(
                color: isOutgoing ? Colors.white : kBlackColor900,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  DateFormat.Hm().format(message.timestamp),
                  style: textTheme.bodySmall?.copyWith(
                    color: isOutgoing
                        ? Colors.white.withOpacity(0.7)
                        : kBlackColor500,
                    fontSize: 10,
                  ),
                ),
                if (isOutgoing) ...<Widget>[
                  const SizedBox(width: 4),
                  Icon(
                    message.status == MessageStatus.sent
                        ? Icons.done
                        : message.status == MessageStatus.delivered
                        ? Icons.done_all
                        : message.status == MessageStatus.read
                        ? Icons.done_all
                        : Icons.access_time,
                    size: 14,
                    color: message.status == MessageStatus.read
                        ? Colors.blue
                        : Colors.white.withOpacity(0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
