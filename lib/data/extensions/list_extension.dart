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
}
