part of '../specialist_details_view.dart';

class CurrentContractSummary extends StatelessWidget {
  final Contract? contract;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final bool isShimmer;

  const CurrentContractSummary({
    required this.contract,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    this.isShimmer = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (contract == null) {
      return const SizedBox.shrink();
    }
    final bool showSalary = !(contract?.isPercentageOnly ?? true);
    final bool showPercentage = !(contract?.isSalaryOnly ?? true);

    return Skeletonizer(
      enabled: isShimmer,
      child: Column(
        children: <Widget>[
          // Contract type
          SimpleTableRow(
            title: LocaleKeys.contract_type.tr(),
            value: contract?.type.name.tr(),
          ),

          // Salary. Shows if the type of contract is
          // salary_percentage_of_income or salary_only
          if (showSalary)
            SimpleTableRow(
              title: LocaleKeys.salary.tr(),
              valueWidget: MoneyText(
                currency: currency,
                value: contract?.salary ?? 0,
              ),
              isDark: true,
            ),

          // Percentage. Shows if the type of contract is
          // salary_percentage_of_income or percentage_only
          if (showPercentage)
            SimpleTableRow(
              title: LocaleKeys.percentage_only.tr(),
              value: '${contract?.percentage.decimalMultiply(100) ?? 0}%',
              isDark: !showSalary,
            ),

          // Created date
          SimpleTableRow(
            title: LocaleKeys.created_at.tr(),
            value:
                '${contract?.createdTime.formatDateToTime(timeFormat: timeFormat)} | ${contract?.createdTime.formatDate(dateFormat: dateFormat)}',
            isDark: showPercentage && showSalary,
          ),
        ],
      ),
    );
  }
}
