import 'package:equatable/equatable.dart';

final class QueryList<T> extends Equatable {
  final List<T> data;
  final int currentPage;
  final int lastPage;

  bool get isLastPage => currentPage == lastPage;

  bool get isNotLastPage => currentPage < lastPage;

  const QueryList({
    this.data = const <Never>[],
    this.currentPage = 0,
    this.lastPage = 0,
  });

  /// Create a QueryList from a JSON object
  ///
  /// params:
  ///  - json: a JSON object, JSON contains two values data and meta.
  ///  - fromJson: a function that converts a JSON object to a model object.
  ///
  /// Returns a QueryList object
  factory QueryList.fromResponse(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final Map<String, dynamic>? pagination = json['meta']?['pagination'];

    return QueryList<T>(
      data: (json['data'] as List<dynamic>).map((e) => fromJson(e)).toList(),
      currentPage: pagination?['currentPage'] ?? 0,
      lastPage: pagination?['totalPages'] ?? 0,
    );
  }

  /// Move to the next page.
  /// Returns QueryList object with old data and new data.
  ///
  QueryList<T> nextPage({
    required Map<String, dynamic> json,
    T Function(Map<String, dynamic>)? fromJson,
    List<T>? newData,
  }) {
    // Add assertion to check if fromJson is null and newData is null then throw an error.
    assert(
      fromJson != null || newData != null,
      'fromJson or newData is required',
    );

    final Map<String, dynamic> pagination = json['meta']['pagination'];

    return QueryList<T>(
      data: data
        ..addAll(
          newData ?? (json['data'] as List<dynamic>).map((e) => fromJson!(e)),
        ),
      currentPage: pagination['currentPage'],
      lastPage: pagination['totalPages'],
    );
  }

  QueryList<T> copyWith({
    List<T>? data,
    int? currentPage,
    int? lastPage,
  }) =>
      QueryList<T>(
        data: data ?? this.data,
        currentPage: currentPage ?? this.currentPage,
        lastPage: lastPage ?? this.lastPage,
      );

  @override
  String toString() =>
      'QueryList{currentPage: $currentPage, lastPage: $lastPage, data: $data}';

  Map<String, dynamic> toMap() => <String, dynamic>{
        'data': this.data,
        'currentPage': this.currentPage,
        'lastPage': this.lastPage,
      };

  factory QueryList.fromMap(Map<String, dynamic> map) => QueryList<T>(
        data: map['data'] as List<T>,
        currentPage: map['currentPage'] as int,
        lastPage: map['lastPage'] as int,
      );

  @override
  List<Object> get props => <Object>[data, currentPage, lastPage];
}
