import 'package:flutter/material.dart';

class PaginationBar extends StatelessWidget {
  const PaginationBar({
    super.key,
    required this.page,
    required this.totalPages,
    required this.totalElements,
    required this.sortBy,
    required this.ascending,
    required this.sortOptions,
    required this.onChanged,
  });

  final int page;
  final int totalPages;
  final int totalElements;
  final String sortBy;
  final bool ascending;

  /// Backend field name -> label.
  final Map<String, String> sortOptions;
  final void Function(int page, String sortBy, bool ascending) onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Sort by'),
        DropdownButton<String>(
          value: sortBy,
          items: [
            for (final o in sortOptions.entries)
              DropdownMenuItem(value: o.key, child: Text(o.value)),
          ],
          onChanged: (value) => onChanged(0, value!, ascending),
        ),
        IconButton(
          tooltip: ascending ? 'Ascending' : 'Descending',
          icon: Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward),
          onPressed: () => onChanged(0, sortBy, !ascending),
        ),
        IconButton(
          tooltip: 'Previous page',
          icon: const Icon(Icons.chevron_left),
          onPressed:
              page > 0 ? () => onChanged(page - 1, sortBy, ascending) : null,
        ),
        Text('Page ${totalPages == 0 ? 0 : page + 1} of $totalPages'
            ' ($totalElements total)'),
        IconButton(
          tooltip: 'Next page',
          icon: const Icon(Icons.chevron_right),
          onPressed: page + 1 < totalPages
              ? () => onChanged(page + 1, sortBy, ascending)
              : null,
        ),
      ],
    );
  }
}
