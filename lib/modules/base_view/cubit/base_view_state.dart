import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';

enum ConnectivityDisplayMode { toast, banner }

class BaseViewState extends Equatable {
  final bool isConnected;
  final bool showConnectivityBanner;
  final ConnectivityDisplayMode connectivityDisplayMode;
  final bool showOnlineToast;
  final bool showSalonSetupBanner;
  final bool suppressExitConfirmation;
  final int setupProgress;
  final List<SetupStep> completedSteps;

  const BaseViewState({
    required this.isConnected,
    required this.showConnectivityBanner,
    required this.connectivityDisplayMode,
    required this.showOnlineToast,
    required this.showSalonSetupBanner,
    required this.suppressExitConfirmation,
    required this.setupProgress,
    required this.completedSteps,
  });

  factory BaseViewState.initial() => const BaseViewState(
    isConnected: true,
    showConnectivityBanner: false,
    connectivityDisplayMode: ConnectivityDisplayMode.toast,
    showOnlineToast: false,
    showSalonSetupBanner: false,
    suppressExitConfirmation: false,
    setupProgress: 0,
    completedSteps: <SetupStep>[],
  );

  BaseViewState copyWith({
    bool? isConnected,
    bool? showConnectivityBanner,
    ConnectivityDisplayMode? connectivityDisplayMode,
    bool? showOnlineToast,
    bool? showSalonSetupBanner,
    bool? suppressExitConfirmation,
    int? setupProgress,
    List<SetupStep>? completedSteps,
  }) => BaseViewState(
    isConnected: isConnected ?? this.isConnected,
    showConnectivityBanner:
        showConnectivityBanner ?? this.showConnectivityBanner,
    connectivityDisplayMode:
        connectivityDisplayMode ?? this.connectivityDisplayMode,
    showOnlineToast: showOnlineToast ?? this.showOnlineToast,
    showSalonSetupBanner: showSalonSetupBanner ?? this.showSalonSetupBanner,
    suppressExitConfirmation:
        suppressExitConfirmation ?? this.suppressExitConfirmation,
    setupProgress: setupProgress ?? this.setupProgress,
    completedSteps: completedSteps ?? this.completedSteps,
  );

  @override
  List<Object?> get props => <Object?>[
    isConnected,
    showConnectivityBanner,
    connectivityDisplayMode,
    showOnlineToast,
    showSalonSetupBanner,
    suppressExitConfirmation,
    setupProgress,
    completedSteps,
  ];
}
