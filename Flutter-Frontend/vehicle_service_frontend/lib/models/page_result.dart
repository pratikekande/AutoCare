class PageResult<T> {
  const PageResult({
    required this.content,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  final List<T> content;
  final int page;
  final int totalPages;
  final int totalElements;
}
