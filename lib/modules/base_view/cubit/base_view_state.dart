import 'package:equatable/equatable.dart';

enum ConnectivityDisplayMode {
  toast,
  banner,
}

class BaseViewState extends Equatable {
  final bool isConnected;
  final bool showConnectivityBanner;
  final ConnectivityDisplayMode connectivityDisplayMode;
  final bool showOnlineToast;
  final bool showSalonSetupBanner;
  final bool showSetupSnackbar;
  final double setupProgress;

  const BaseViewState({
    required this.isConnected,
    required this.showConnectivityBanner,
    required this.connectivityDisplayMode,
    required this.showOnlineToast,
    required this.showSalonSetupBanner,
    required this.showSetupSnackbar,
    required this.setupProgress,
  });

  factory BaseViewState.initial() => const BaseViewState(
        isConnected: true,
        showConnectivityBanner: false,
        connectivityDisplayMode: ConnectivityDisplayMode.toast,
        showOnlineToast: false,
        showSalonSetupBanner: false, // Will be controlled by salon setup status
        showSetupSnackbar: false,
        setupProgress: 0.0,
      );

  BaseViewState copyWith({
    bool? isConnected,
    bool? showConnectivityBanner,
    ConnectivityDisplayMode? connectivityDisplayMode,
    bool? showOnlineToast,
    bool? showSalonSetupBanner,
    bool? showSetupSnackbar,
    double? setupProgress,
  }) =>
      BaseViewState(
        isConnected: isConnected ?? this.isConnected,
        showConnectivityBanner:
            showConnectivityBanner ?? this.showConnectivityBanner,
        connectivityDisplayMode:
            connectivityDisplayMode ?? this.connectivityDisplayMode,
        showOnlineToast: showOnlineToast ?? this.showOnlineToast,
        showSalonSetupBanner: showSalonSetupBanner ?? this.showSalonSetupBanner,
        showSetupSnackbar: showSetupSnackbar ?? this.showSetupSnackbar,
        setupProgress: setupProgress ?? this.setupProgress,
      );

  @override
  List<Object?> get props => <Object?>[
        isConnected,
        showConnectivityBanner,
        connectivityDisplayMode,
        showOnlineToast,
        showSalonSetupBanner,
        showSetupSnackbar,
        setupProgress,
      ];
}
