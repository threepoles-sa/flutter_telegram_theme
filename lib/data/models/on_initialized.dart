import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class OnInitialized extends Equatable {
  final Function({BuildContext? context})? onInitialized;

  const OnInitialized({
    this.onInitialized,
  });

  void call({BuildContext? context});

  @override
  List<Object?> get props => <Object?>[
        onInitialized,
      ];
}

final class ImplementedOnInitialized extends OnInitialized {
  const ImplementedOnInitialized({
    super.onInitialized,
  });

  @override
  void call({BuildContext? context}) => onInitialized?.call(context: context);

  ImplementedOnInitialized copyWith({
    Function({BuildContext? context})? onInitialized,
  }) =>
      ImplementedOnInitialized(
        onInitialized: onInitialized ?? this.onInitialized,
      );

  @override
  List<Object?> get props => <Object?>[
        onInitialized,
      ];
}
