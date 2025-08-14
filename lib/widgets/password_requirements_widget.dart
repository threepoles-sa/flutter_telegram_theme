import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class PasswordRequirement {
  final String text;
  final bool Function(String) validator;

  const PasswordRequirement({
    required this.text,
    required this.validator,
  });
}

class PasswordRequirementsWidget extends StatelessWidget {
  final String password;
  final List<PasswordRequirement> requirements;
  final TextTheme textTheme;

  const PasswordRequirementsWidget({
    required this.password,
    required this.requirements,
    required this.textTheme,
    super.key,
  });

  int get _passwordStrength {
    int strength = 0;
    for (final PasswordRequirement requirement in requirements) {
      if (requirement.validator(password)) {
        strength++;
      }
    }
    return strength;
  }

  Color get _strengthColor {
    final int total = requirements.length;
    if (total == 0) {
      return Colors.grey;
    }
    final double percent = _passwordStrength / total;
    if (percent <= 0.2) {
      return Colors.red;
    } else if (percent <= 0.4) {
      return Colors.orange;
    } else if (percent <= 0.6) {
      return Colors.yellow.shade700;
    } else if (percent <= 0.8) {
      return Colors.lightGreen;
    } else if (percent < 1.0) {
      return Colors.green;
    } else {
      return Colors.green.shade700;
    }
  }

  Widget _buildPasswordRequirement(String text, bool isMet) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: 16.0,
              height: 16.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isMet ? Colors.green : Colors.grey.shade300,
                border: Border.all(
                  color: isMet ? Colors.green : Colors.grey.shade400,
                  width: 1.5,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isMet
                    ? const Icon(
                        Icons.check,
                        key: ValueKey('check'),
                        size: 12.0,
                        color: Colors.white,
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
              ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: textTheme.bodySmall?.copyWith(
                      color:
                          isMet ? Colors.green.shade700 : Colors.grey.shade600,
                      fontWeight: isMet ? FontWeight.w500 : FontWeight.normal,
                    ) ??
                    const TextStyle(),
                child: Text(text),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              kPrimaryColor.withOpacity(0.1),
              kPrimaryColor.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: kPrimaryColor.withOpacity(0.4),
            width: 1.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: kPrimaryColor.withOpacity(0.1),
              blurRadius: 8.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: kWhiteColor,
                    size: 20.0,
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    LocaleKeys.password_requirements.tr(),
                    style: textTheme.bodyMedium?.copyWith(
                      color: kBlackColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$_passwordStrength/${requirements.length}',
                  style: textTheme.bodySmall?.copyWith(
                    color: kPrimaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            // Progress bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4.0,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2.0),
                color: Colors.grey.shade300,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: requirements.isNotEmpty
                    ? _passwordStrength / requirements.length
                    : 0.0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2.0),
                    color: _strengthColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12.0),
            ...requirements.map(
                (PasswordRequirement requirement) => _buildPasswordRequirement(
                      requirement.text,
                      requirement.validator(password),
                    )),
          ],
        ),
      );
}
