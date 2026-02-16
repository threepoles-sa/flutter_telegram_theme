import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';

class AppearanceWelcomeTextField extends StatefulWidget {
  const AppearanceWelcomeTextField({required this.settings, super.key});

  final AppearanceSettings settings;

  @override
  State<AppearanceWelcomeTextField> createState() =>
      _AppearanceWelcomeTextFieldState();
}

class _AppearanceWelcomeTextFieldState
    extends State<AppearanceWelcomeTextField> {
  late final TextEditingController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize the controller with the current value once loaded
    if (!_initialized && widget.settings.welcomeText != null) {
      _controller.text = widget.settings.welcomeText!;
      _initialized = true;
    }
  }

  @override
  void didUpdateWidget(covariant AppearanceWelcomeTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controller if settings changed (e.g., after save)
    if (!_initialized && widget.settings.welcomeText != null) {
      _controller.text = widget.settings.welcomeText!;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BorderlessTextField(
          controller: _controller,
          minLines: 4,
          maxLines: 4,
          hintText: LocaleKeys.welcome_text_placeholder.tr(),
          onChanged: (String value) {
            context.read<AppearanceCubit>().updateWelcomeText(value);
          },
        ),
      ],
    ),
  );
}
