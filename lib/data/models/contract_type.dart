enum ContractType {
  salary_only,
  percentage_only,
  salary_percentage_of_income;

  bool get isSalaryOnly => this == ContractType.salary_only;
  bool get isPercentageOnly => this == ContractType.percentage_only;
  bool get isSalaryPercentageOfIncome =>
      this == ContractType.salary_percentage_of_income;
}
