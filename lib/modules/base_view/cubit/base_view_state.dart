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

  const BaseViewState({
    required this.isConnected,
    required this.showConnectivityBanner,
    required this.connectivityDisplayMode,
    required this.showOnlineToast,
  });

  factory BaseViewState.initial() => const BaseViewState(
        isConnected: true,
        showConnectivityBanner: false,
        connectivityDisplayMode: ConnectivityDisplayMode.toast,
        showOnlineToast: false,
      );

  BaseViewState copyWith({
    bool? isConnected,
    bool? showConnectivityBanner,
    ConnectivityDisplayMode? connectivityDisplayMode,
    bool? showOnlineToast,
  }) =>
      BaseViewState(
        isConnected: isConnected ?? this.isConnected,
        showConnectivityBanner:
            showConnectivityBanner ?? this.showConnectivityBanner,
        connectivityDisplayMode:
            connectivityDisplayMode ?? this.connectivityDisplayMode,
        showOnlineToast: showOnlineToast ?? this.showOnlineToast,
      );

  @override
  List<Object?> get props => <Object?>[
        isConnected,
        showConnectivityBanner,
        connectivityDisplayMode,
        showOnlineToast,
      ];
}
