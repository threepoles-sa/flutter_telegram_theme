/// This class is used to store the temporary cache data.
/// It is used to store the data that is used in the app for a short period of time.
/// Like:
/// - Saving working hours from Google Map on register process.
class TempCache {
  /// The working hours of the salon.
  final Map<String, DateTime>? workingHours;

  TempCache({
    this.workingHours,
  });

  TempCache copyWith({
    Map<String, DateTime>? workingHours,
  }) =>
      TempCache(
        workingHours: workingHours ?? this.workingHours,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'workingHours': workingHours,
      };

  factory TempCache.fromMap(Map<String, dynamic> map) => TempCache(
        workingHours: map['workingHours'] as Map<String, DateTime>,
      );

  @override
  String toString() => 'TempCache{workingHours: $workingHours}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TempCache &&
          runtimeType == other.runtimeType &&
          workingHours == other.workingHours;

  @override
  int get hashCode => workingHours.hashCode;
}
