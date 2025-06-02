import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/terms_conditions/data/models/terms_model.dart';
import 'package:salon_template/modules/terms_conditions/data/models/terms_section_model.dart';
import 'package:salon_template/modules/terms_conditions/data/repos/terms_repository.dart';
import 'package:salon_template/modules/terms_conditions/widgets/contact_section_widget.dart';
import 'package:salon_template/modules/terms_conditions/widgets/terms_section_widget.dart';

@RoutePage()
class TermsAndConditionsView extends StatefulWidget {
  const TermsAndConditionsView({super.key});

  @override
  State<TermsAndConditionsView> createState() => _TermsAndConditionsViewState();
}

class _TermsAndConditionsViewState extends State<TermsAndConditionsView> {
  final TermsRepository _termsRepository = TermsRepository();
  late TermsModel _termsModel;

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  void _loadTerms() {
    final TermsModel terms = _termsRepository.getTerms();
    setState(() {
      _termsModel = terms;
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.terms_and_conditions.tr(),
          ),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Main content
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                '${LocaleKeys.last_updated.tr()}: ${DateFormat.yMMMMd(context.locale.languageCode).format(_termsModel.lastUpdated)}',
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kDarkWhiteColor500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Terms sections
                          ..._termsModel.sections
                              .asMap()
                              .entries
                              .map((MapEntry<int, TermsSection> entry) {
                            final int index = entry.key;
                            final TermsSection section = entry.value;
                            final bool isLast =
                                index == _termsModel.sections.length - 1;

                            if (isLast &&
                                section
                                    .getTitle('en')
                                    .toLowerCase()
                                    .contains('contact')) {
                              return ContactSectionWidget(
                                section: section,
                                contactEmail: _termsModel.contactEmail,
                              );
                            }

                            return TermsSectionWidget(
                              section: section,
                              isLast: isLast,
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Accept button at the bottom
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      LocaleKeys.ok.tr(),
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
