import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// White rounded table card matching the React `table` styles.
/// Scrolls horizontally on narrow screens and stretches on wide ones.
class AppDataTable extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyMessage = 'No records found.',
  });

  final List<String> columns;
  final List<List<Widget>> rows;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: AppColors.divider),
                    child: DataTable(
                      showCheckboxColumn: false,
                      headingRowColor:
                          const WidgetStatePropertyAll(AppColors.tableHeader),
                      headingRowHeight: 44,
                      headingTextStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textLabel,
                      ),
                      dataTextStyle: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textBody,
                      ),
                      dataRowMinHeight: 52,
                      dataRowMaxHeight: 56,
                      columnSpacing: 24,
                      horizontalMargin: 16,
                      columns: [
                        for (final c in columns)
                          DataColumn(label: Text(c)),
                      ],
                      rows: [
                        for (final cells in rows)
                          DataRow(
                            cells: [for (final w in cells) DataCell(w)],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(child: Text(emptyMessage)),
                ),
            ],
          );
        },
      ),
    );
  }
}
