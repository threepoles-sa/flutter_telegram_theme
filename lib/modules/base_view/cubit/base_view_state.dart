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
  final int setupProgress;

  const BaseViewState({
    required this.isConnected,
    required this.showConnectivityBanner,
    required this.connectivityDisplayMode,
    required this.showOnlineToast,
    required this.showSalonSetupBanner,
    required this.setupProgress,
  });

  factory BaseViewState.initial() => const BaseViewState(
        isConnected: true,
        showConnectivityBanner: false,
        connectivityDisplayMode: ConnectivityDisplayMode.toast,
        showOnlineToast: false,
        showSalonSetupBanner: false,
        setupProgress: 0,
      );

  BaseViewState copyWith({
    bool? isConnected,
    bool? showConnectivityBanner,
    ConnectivityDisplayMode? connectivityDisplayMode,
    bool? showOnlineToast,
    bool? showSalonSetupBanner,
    int? setupProgress,
  }) =>
      BaseViewState(
        isConnected: isConnected ?? this.isConnected,
        showConnectivityBanner:
            showConnectivityBanner ?? this.showConnectivityBanner,
        connectivityDisplayMode:
            connectivityDisplayMode ?? this.connectivityDisplayMode,
        showOnlineToast: showOnlineToast ?? this.showOnlineToast,
        showSalonSetupBanner: showSalonSetupBanner ?? this.showSalonSetupBanner,
        setupProgress: setupProgress ?? this.setupProgress,
      );

  @override
  List<Object?> get props => <Object?>[
        isConnected,
        showConnectivityBanner,
        connectivityDisplayMode,
        showOnlineToast,
        showSalonSetupBanner,
        setupProgress,
      ];
}
