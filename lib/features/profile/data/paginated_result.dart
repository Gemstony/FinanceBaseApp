class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.isStale = false,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isStale;

  bool get hasMore => currentPage < lastPage;

  PaginatedResult<T> asStale() => PaginatedResult<T>(
    items: items,
    currentPage: currentPage,
    lastPage: lastPage,
    total: total,
    isStale: true,
  );
}
