import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/filter_data.dart';

class PurchaseDataFilter extends FilterData {
  final List<String> categories;

  const PurchaseDataFilter({
    this.categories = const <String>[],
    super.name = '',
    super.paymentMethods = const <PaymentMethod>[],
    super.specialistsIds = const <String>[],
    super.statuses = const <ElementStatus>[],
    super.startDate,
    super.endDate,
    super.sortBy,
    super.isSortAscending = true,
    super.isDateFilterFixed = false,
    super.isAllMonthsSelected = true,
  });

  @override
  PurchaseDataFilter copyWith({
    String? name,
    List<PaymentMethod>? paymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
    List<String>? categories,
    DateTime? startDate,
    DateTime? endDate,
    SortBy? sortBy,
    List<ElementStatus>? statuses,
    bool? isSortAscending,
    bool? isDateFilterFixed,
    bool? isAllMonthsSelected,
    bool removeSortBy = false,
  }) =>
      PurchaseDataFilter(
        name: name ?? this.name,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        specialistsIds: specialistsIds ?? this.specialistsIds,
        categories: categories ?? this.categories,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        sortBy: removeSortBy ? null : sortBy ?? this.sortBy,
        statuses: statuses ?? this.statuses,
        isSortAscending: isSortAscending ?? this.isSortAscending,
        isAllMonthsSelected: isAllMonthsSelected ?? this.isAllMonthsSelected,
        isDateFilterFixed: isDateFilterFixed ?? this.isDateFilterFixed,
      );

  bool get isCategoriesFilterEmpty => categories.isEmpty;

  void onSelectedCategory(String category) => categories.onSelect(category);

  @override
  bool get isEmpty => super.isEmpty && categories.isEmpty;

  @override
  bool get isNotEmpty => super.isNotEmpty || categories.isNotEmpty;

  @override
  void clearAll() {
    super.clearAll();
    categories.clear();
  }

  @override
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> map = super.toMap();
    map['categories_ids'] = categories;
    return map;
  }

  @override
  factory PurchaseDataFilter.fromMap(Map<String, dynamic> map) =>
      PurchaseDataFilter(
        name: map['name'] as String,
        paymentMethods: map['paymentMethods'] as List<PaymentMethod>,
        specialistsIds: map['specialistsIds'] as List<String>,
        startDate: map['startDate'] as DateTime,
        endDate: map['endDate'] as DateTime,
        sortBy: SortBy.values.firstWhere(
          (SortBy e) => e.toString() == map['sortBy'],
        ),
        statuses: ElementStatus.values
            .where((ElementStatus e) => map['statuses'].contains(e.toString()))
            .toList(),
        isSortAscending: map['isSortAscending'] as bool,
        isDateFilterFixed: map['isDateFilterFixed'] as bool,
        isAllMonthsSelected: map['isAllMonthsSelected'] as bool,
      );

  @override
  List<Object?> get props => <Object?>[
        ...super.props,
        categories,
      ];
}
