import 'dart:collection';

class Paged<T> {
  final UnmodifiableListView<T> items;
  final bool hasMore;
  final int total;
  final int page;
  final int limit;

  Paged({
    required List<T> items,
    required this.hasMore,
    required this.total,
    required this.page,
    required this.limit,
  }) : items = UnmodifiableListView(items);
}
