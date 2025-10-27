import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_page_data_model.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class OnboardingPageContent extends StatefulWidget {
  final OnboardingPageDataModel data;
  final bool isActive;

  const OnboardingPageContent({
    required this.data,
    required this.isActive,
    super.key,
  });

  @override
  State<OnboardingPageContent> createState() => _OnboardingPageContentState();
}

class _OnboardingPageContentState extends State<OnboardingPageContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _offset = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.isActive) {
        _controller.forward();
      } else {
        _controller.value = 0;
      }
    });
  }

  @override
  void didUpdateWidget(covariant OnboardingPageContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String languageCode = context.locale.languageCode;
    final String title =
        widget.data.title[languageCode] ?? widget.data.title['en']!;
    final String subtitle =
        widget.data.subtitle[languageCode] ?? widget.data.subtitle['en']!;
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Expanded(
          flex: 4,
          child: Center(
            child: FadeTransition(
              opacity: _opacity,
              child: SlideTransition(
                position: _offset,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    widget.data.imagePath,
                    key: ValueKey<String>(widget.data.imagePath),
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),

        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.textTheme.titleLarge,
                  ),
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}