import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';

/// Model for paginated subscription history.
class SubscriptionHistory extends Equatable {
  const SubscriptionHistory({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.total,
  });

  final List<Subscription> items;
  final int page;
  final int pageSize;
  final int totalPages;
  final int total;

  factory SubscriptionHistory.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dataList =
        json['data'] as List<dynamic>? ?? json['items'] as List<dynamic>? ?? <dynamic>[];
    final List<Subscription> items = dataList
        .map((dynamic item) =>
            Subscription.fromJson(item as Map<String, dynamic>))
        .toList();

    final Map<String, dynamic> meta =
        json['meta']?['pagination'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final int total =
        json['total'] as int? ?? meta['total'] as int? ?? items.length;
    final int page = meta['currentPage'] as int? ?? 1;
    final int pageSize = meta['perPage'] as int? ?? 5;
    final int totalPages = meta['totalPages'] as int? ??
        ((total / pageSize).ceil().clamp(1, double.infinity)).toInt();

    return SubscriptionHistory(
      items: items,
      page: page,
      pageSize: pageSize,
      totalPages: totalPages,
      total: total,
    );
  }

  factory SubscriptionHistory.dummy() {
    return SubscriptionHistory(
      items: List<Subscription>.generate(5, (_) => Subscription.dummy()),
      page: 1,
      pageSize: 5,
      totalPages: 10,
      total: 50,
    );
  }

  bool get hasNextPage => page < totalPages;
  bool get hasPreviousPage => page > 1;
  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => <Object?>[items, page, pageSize, totalPages, total];
}
