import 'package:flutter/material.dart';
import '../models/service_status.dart';

/// Colored pill: Overdue (red), Due soon (amber), On track (green), No due date (grey).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.daysUntilDue});

  final ServiceStatus status;
  final int? daysUntilDue;

  String get _label {
    final days = daysUntilDue ?? 0;
    switch (status) {
      case ServiceStatus.overdue:
        {
          final overdueDays = -days;
          return 'Overdue by $overdueDays ${overdueDays == 1 ? 'day' : 'days'}';
        }
      case ServiceStatus.dueSoon:
        if (days == 0) return 'Due today';
        return 'Due in $days ${days == 1 ? 'day' : 'days'}';
      case ServiceStatus.ok:
        return 'On track';
      case ServiceStatus.noData:
        return 'No due date';
    }
  }

  (Color, Color) get _colors {
    switch (status) {
      case ServiceStatus.overdue:
        return (const Color(0xFFB91C1C), const Color(0xFFFEE2E2));
      case ServiceStatus.dueSoon:
        return (const Color(0xFFB45309), const Color(0xFFFEF3C7));
      case ServiceStatus.ok:
        return (const Color(0xFF15803D), const Color(0xFFDCFCE7));
      case ServiceStatus.noData:
        return (const Color(0xFF475569), const Color(0xFFF1F5F9));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}