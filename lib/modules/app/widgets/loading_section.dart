import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/app/widgets/spinning_loader.dart';
import 'package:super_animations/super_animations.dart';

enum LoadingState { initial, loading, success }

// Tween that interpolates enum values by their index. Necessary because
// default Tween<T> expects numeric operations (+, -, *), which enums lack.
class LoadingStateTween extends Tween<LoadingState> {
  LoadingStateTween({super.begin, super.end});

  @override
  LoadingState lerp(double t) {
    final int start = begin?.index ?? 0;
    final int finish = end?.index ?? 0;
    final int idx = (start + (finish - start) * t).round().clamp(
      0,
      LoadingState.values.length - 1,
    );
    return LoadingState.values[idx];
  }
}

class LoadingSection extends StatelessWidget {
  final String title;
  final LoadingState state;
  const LoadingSection({required this.title, required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    const Duration animationDuration = Duration(milliseconds: 400);

    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        // AnimatedSwitcher to transition between loading states (dots, checkmark, etc.)
        SuperAnimatedListSwitcher(
          currentIndex: state.index,
          animations: <SuperAnimationStep>[
            // fade + slight scale when changing icon
            const SuperAnimationStep.fade(
              duration: animationDuration,
            ),
            const SuperAnimationStep.scale(
              begin: 0.8,
              end: 1.0,
              duration: animationDuration,
            ),
          ],
          items: <Widget>[
            // Initial state - show nothing
            kEmptyWidget,

            // Loading state - show progressiveDots
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: SpinningLoader(size: 40),
            ),

            // Success state - show checkbox icon
            const SizedBox.square(
              dimension: 40,
              child: Checkbox(
                value: true,
                onChanged: null,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                visualDensity: VisualDensity(horizontal: 0, vertical: 0),
                splashRadius: 0,
                tristate: false,
              ),
            ),
          ],
        ),

        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: SuperAnimatedValue<LoadingState>(
              value: state,
              animations: <SuperAnimationStep>[
                const SuperAnimationStep.fade(
                  duration: animationDuration,
                ),
                const SuperAnimationStep.scale(
                  begin: 0.9,
                  end: 1.0,
                  duration: animationDuration,
                ),
              ],
              tweenBuilder: (LoadingState? begin, LoadingState? end) =>
                  LoadingStateTween(
                    begin: begin ?? LoadingState.initial,
                    end: end ?? LoadingState.initial,
                  ),
              builder: (BuildContext context, LoadingState state) {
                final Color textColor = state == LoadingState.loading
                    ? colorScheme.onSurface
                    : state == LoadingState.success
                        ? colorScheme.primary
                        : colorScheme.surfaceBright;
                return AnimatedDefaultTextStyle(
                  duration: animationDuration,
                  style: TextStyle(
                    fontSize: state == LoadingState.loading ? 25 : 20,
                    color: textColor,
                    fontFamily: kAppFont,
                  ),
                  child: Text(
                    key: ValueKey('title_$state'),
                    title,
                    softWrap: true,
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
