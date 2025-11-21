import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/animated_background.dart';

/// A reusable scaffold that renders the animated onboarding background
/// and places your content on top. Useful for Register/OTP screens
/// to visually match the onboarding theme.
class OnboardingBackgroundScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? progressWidget;

  const OnboardingBackgroundScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.progressWidget,
  });

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Stack(
      children: <Widget>[
        const Positioned.fill(
          child: AnimatedBackground(
            isExpanded: true,
            revealCenter: null,
            shakeToken: 0,
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: appBar,
          body: SafeArea(
            child: Column(
              children: <Widget>[
                if (progressWidget != null) progressWidget!,
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
