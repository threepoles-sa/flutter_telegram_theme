extension ListExtension<T> on List<T> {
  /// Returns the different items between two lists
  /// If the [comparativeList] does not contain an item that is in the list, add it to the returned list.
  ///
  List<T> getDifference(List<T> comparativeList) {
    final List<T> differentList = <T>[];

    forEach((final T element) {
      if (!comparativeList.contains(element)) {
        differentList.add(element);
      }
    });

    return differentList;
  }

  /// Check if the list contains the [element].
  /// If the [element] is already in the list, remove it.
  /// If the [element] is not in the list, add it.
  ///
  void onSelect(T element) =>
      contains(element) ? remove(element) : add(element);

  /// Returns the last index of the list.
  /// If the list is empty, returns -1.
  ///
  int get lastIndex => isEmpty ? -1 : length - 1;

  /// Deep compare two lists.
  bool deepEquals(List<T> other) {
    if (identical(this, other)) {
      return true;
    }
    if (length != other.length) {
      return false;
    }
    for (int i = 0; i < length; i++) {
      if (this[i] != other[i]) {
        return false;
      }
    }
    return true;
  }

  /// Check if the list is null or empty.
  bool get isBlank => isBlankList(this);

  /// Check if the list is not null and not empty.
  bool get isNotBlank => !isBlank;
}

/// Nullable extension for List
extension NullableListExtension<T> on List<T>? {
  /// Check if the list is null or empty.
  bool get isBlank => isBlankList(this);

  /// Check if the list is not null and not empty.
  bool get isNotBlank => !isBlank;
}

/// Check if the list is null or empty.
bool isBlankList<T>(List<T>? list) => list == null || list.isEmpty;
