import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:three_poles_core_app/global.dart';

/// Custom [BlocObserver] which observes all bloc and cubit instances.
class SimpleBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);

    logger.t('Bloc onChange \nBloc: $bloc\nChange: $change');
  }

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);

    logger.t('Bloc onCreate \nBloc: $bloc\n');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    logger.t('Bloc onTransition \nBloc: $bloc\nTransition: $transition');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);

    logger.e('Bloc onError', error: error, stackTrace: stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);

    logger.t('Bloc onClose \nBloc: $bloc\n');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);

    logger.t('Bloc onEvent \nBloc: $bloc\nEvent: $event');
  }
}
