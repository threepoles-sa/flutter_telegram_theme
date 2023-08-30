class MonthLabel {
  MonthLabel();

  static final arMonths = {
    "January": "يناير",
    "February": "فبراير",
    "March": "مارس",
    "April": "أبريل",
    "May": "مايو",
    "June": "يونيو",
    "July": "يوليو",
    "August": "أغسطس",
    "September": "سبتمبر",
    "October": "أكتوبر",
    "November": "نوفمبر",
    "December": "ديسمبر",
  };

  static final enMonths = {
    "January": "January",
    "February": "February",
    "March": "March",
    "April": "April",
    "May": "May",
    "June": "June",
    "July": "July",
    "August": "August",
    "September": "September",
    "October": "October",
    "November": "November",
    "December": "December",
  };

  static String? getMonthName(String local, String month) {
    return local == 'ar' ? arMonths[month] : enMonths[month];
  }

  static String? getMonthNameFromIndex(String local, int month) {
    return local == 'ar'
        ? arMonths.values.toList()[month++]
        : enMonths.values.toList()[month++];
  }
}
