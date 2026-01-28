import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
// import 'package:in_app_whatsapp/in_app_whatsapp.dart';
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
  bool _cubitsAssigned = false;
  // late final ChatListCubit _chatListCubit;
  // late final BotCubit _botCubit;
  // late final ChatCubit _chatCubit;

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   if (!_isInitialized) {
  //     // Initialize ModuleConfig with context on first build and wait
  //     // for the module's DI to complete before continuing.
  //     ShareekWhatsLocator.configureDependencies(
  //           globalAppRouter.navigatorKey.currentContext ?? context,
  //         )
  //         .then((_) {
  //           if (mounted) {
  //             // Assign cubit instances from GetIt once after DI completes.
  //             if (!_cubitsAssigned) {
  //               try {
  //                 _chatListCubit = GetIt.I<ChatListCubit>();
  //                 _botCubit = GetIt.I<BotCubit>();
  //                 _chatCubit = GetIt.I<ChatCubit>();
  //               } catch (e) {
  //                 // If any cubit is missing, rethrow to surface the error during testing.
  //                 rethrow;
  //               }
  //               _cubitsAssigned = true;
  //             }

  //             setState(() {
  //               _isInitialized = true;
  //             });
  //           }
  //         })
  //         .catchError((e, s) {
  //           // Log and still allow the UI to render so the app doesn't hang.
  //           // If DI failed, GetIt lookups will still error — that's intended
  //           // so the developer can see the root cause during testing.
  //           // Consider showing an error UI here if you prefer.
  //           // ignore: avoid_print
  //           print('ShareekWhats DI configuration failed: $e');
  //           if (mounted) {
  //             setState(() {
  //               _isInitialized = true;
  //             });
  //           }
  //         });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return SizedBox.shrink();
    // if (!_isInitialized) {
    //   return const Scaffold(body: Center(child: CircularProgressIndicator()));
    // }

    // if (!_cubitsAssigned) {
    //   // If DI completed earlier (unlikely), try to assign on build as a fallback.
    //   try {
    //     _chatListCubit = GetIt.I<ChatListCubit>();
    //     _botCubit = GetIt.I<BotCubit>();
    //     _chatCubit = GetIt.I<ChatCubit>();
    //     _cubitsAssigned = true;
    //   } catch (_) {
    //     // Let build proceed; errors will surface where cubits are required.
    //   }
    // }

    // return MultiBlocProvider(
    //   providers: <BlocProvider<dynamic>>[
    //     if (_cubitsAssigned)
    //       BlocProvider<ChatListCubit>.value(value: _chatListCubit),
    //     if (_cubitsAssigned) BlocProvider<BotCubit>.value(value: _botCubit),
    //     if (_cubitsAssigned) BlocProvider<ChatCubit>.value(value: _chatCubit),
    //   ],
    //   child: _cubitsAssigned
    //       ? _ShareekWhatsBody(
    //           chatListCubit: _chatListCubit,
    //           botCubit: _botCubit,
    //           chatCubit: _chatCubit,
    //         )
    //       : const _ShareekWhatsBody(),
    // );
  }
}

// class _ShareekWhatsBody extends StatelessWidget {
//   const _ShareekWhatsBody({this.chatListCubit, this.botCubit, this.chatCubit});

//   final ChatListCubit? chatListCubit;
//   final BotCubit? botCubit;
//   final ChatCubit? chatCubit;

//   @override
//   Widget build(BuildContext context) => ChatListView(
//     title: LocaleKeys.shareek_whats.tr(),
//     extraActions: <Widget>[
//       BlocBuilder<BotCubit, BotState>(
//         bloc: botCubit,
//         builder: (BuildContext context, BotState state) => state.isInitializing
//             ? LoadingAnimationWidget.staggeredDotsWave(
//                 color: context.appTheme.primaryColor,
//                 size: 30,
//               )
//             : state.isActive
//             ? IconButton(
//                 icon: const Icon(Icons.circle, color: Colors.green, size: 16),
//                 onPressed: () {},
//                 tooltip: 'Bot is running',
//               )
//             : IconButton(
//                 icon: const Icon(Icons.circle, color: Colors.red, size: 16),
//                 onPressed: () =>
//                     context.appRouter.push(const ShareekWhatsConfigRoute()),
//                 tooltip: 'Bot is not running',
//               ),
//       ),
//       IconButton(
//         icon: const Icon(Icons.settings),
//         onPressed: () =>
//             context.appRouter.push(const ShareekWhatsConfigRoute()),
//       ),
//     ],
//   );
// }
