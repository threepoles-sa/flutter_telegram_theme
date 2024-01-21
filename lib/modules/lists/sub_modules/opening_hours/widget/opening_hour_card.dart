part of '../opening_hours_view.dart';

class OpeningHourCard extends StatelessWidget {
  final WeekDay weekDay;
  final Function(int) onRemovePeriod;
  final Function() onAddPeriod;
  final Function(bool?) onStatusChanged;
  final bool isExpanded;

  const OpeningHourCard({
    required this.weekDay,
    required this.onRemovePeriod,
    required this.onAddPeriod,
    required this.onStatusChanged,
    super.key,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;

    return Card(
      elevation: 0.0,
      child: ExpansionTile(
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Day name and opening hours
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0, bottom: 8),
                    child: Text(
                      weekDay.name.tr(),
                      style: textTheme.titleMedium,
                    ),
                  ),
                  weekDay.isOpen
                      ? Text(
                          weekDay.periods
                              .map(
                                (Period e) =>
                                    '${e.from.formatDateToTime()} - ${e.to.formatDateToTime()}',
                              )
                              .join(' . '),
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge?.copyWith(
                            color: kDarkWhiteColor400,
                          ),
                        )
                      : Text(
                          LocaleKeys.closed.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kRedColor,
                          ),
                        ),
                ],
              ),
            ),

            // Status switch
            Switch(
              value: weekDay.isOpen,
              onChanged: onStatusChanged,
            ),
          ],
        ),
        children: <Widget>[
          ...weekDay.periods.map(
            (Period period) {
              logger.i('$weekDay\n ${weekDay.periods.indexOf(period)}');
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                textBaseline: TextBaseline.ideographic,
                children: <Widget>[
                  // From
                  Expanded(
                    child: FieldContainer(
                      text: period.from.formatDateToTime(),
                    ),
                  ),

                  // To
                  Expanded(
                    child: FieldContainer(
                      text: period.to.formatDateToTime(),
                    ),
                  ),

                  // Remove period
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        onRemovePeriod(weekDay.periods.indexOf(period)),
                    child: const Icon(
                      Icons.delete_outlined,
                      color: kRedColor,
                    ),
                  ),
                ],
              );
            },
          ),

          // Add new period
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAddPeriod,
            child: RichText(
              text: TextSpan(
                style: textTheme.titleMedium?.copyWith(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w400,
                ),
                children: <InlineSpan>[
                  const WidgetSpan(child: Icon(Icons.add)),
                  TextSpan(
                    text: ' ${LocaleKeys.add_work_hours.tr()}',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FieldContainer extends StatelessWidget {
  final String text;

  const FieldContainer({required this.text, super.key});

  @override
  Widget build(BuildContext context) => Container(
        decoration: kInputDecoration,
        height: 50,
        margin: const EdgeInsetsDirectional.only(
          end: 8.0,
          top: 0.0,
          bottom: 16.0,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
        ),
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          style: context.textTheme.titleSmall?.copyWith(
            color: kDarkWhiteColor400,
            fontWeight: FontWeight.w400,
          ),
        ),
      );
}
