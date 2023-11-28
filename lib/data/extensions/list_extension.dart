extension ListExtension<T> on List<T> {
  /// Returns the different items between two lists
  List<T> getDifference(List<T> comparativeList) {
    final List<T> differentList = <T>[];

    forEach((final T element) {
      if (!comparativeList.contains(element)) {
        differentList.add(element);
      }
    });

    return differentList;
  }

  void onSelect(T element) =>
      contains(element) ? remove(element) : add(element);
}
