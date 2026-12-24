import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../blocs/common.dart';
import '../blocs/dashboard/dashboard_cubit.dart';
import '../blocs/dashboard/dashboard_state.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../models/dashboard_data.dart';
import '../widgets/app_data_table.dart';
import '../widgets/page_body.dart';
import '../widgets/send_invoice_button.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_chip.dart';
import '../widgets/status_views.dart';
import '../widgets/vehicle_link.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          switch (state.status) {
            case LoadStatus.initial:
            case LoadStatus.loading:
              return const LoadingView();
            case LoadStatus.failure:
              return ErrorView(
                message: state.error ?? 'Failed to load dashboard.',
                onRetry: context.read<DashboardCubit>().load,
              );
            case LoadStatus.success:
              return _DashboardContent(data: state.data!);
          }
        },
      ),
    );
  }
}

String _monthLabel(String yearMonth) {
  final d = DateTime.tryParse('$yearMonth-01');
  return d == null ? yearMonth : DateFormat('MMM yy').format(d);
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final stats = [
      StatCard(label: 'Total Vehicles', value: '${data.totalVehicles}'),
      StatCard(label: 'Total Services', value: '${data.totalServices}'),
      StatCard(
        label: 'Total Service Cost',
        value: formatCurrency(data.totalServiceCost),
      ),
      StatCard(
        label: 'Overdue',
        value: '${data.overdueVehicles}',
        valueColor: AppColors.danger,
      ),
      StatCard(
        label: 'Due Soon',
        value: '${data.dueSoonVehicles}',
        valueColor: AppColors.warning,
      ),
    ];

    final revenueItems = [
      for (final m in data.monthlyRevenue)
        _BarItem(
          label: _monthLabel(m.month),
          value: m.total,
          display: formatCurrency(m.total),
        ),
    ];
    final typeItems = [
      for (final t in data.serviceTypeBreakdown)
        _BarItem(
          label: t.serviceType,
          value: t.count.toDouble(),
          display: '${t.count}',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Dashboard', size: 24),
        const SizedBox(height: 24),
        _StatsGrid(children: stats),
        const SizedBox(height: 32),
        const _SectionTitle('Needs Attention'),
        const SizedBox(height: 16),
        AppDataTable(
          emptyMessage: 'All vehicles are up to date.',
          columns: const [
            'Vehicle Number',
            'Owner',
            'Phone',
            'Next Service',
            'Status',
          ],
          rows: [
            for (final v in data.attentionVehicles)
              [
                VehicleLink(vehicleId: v.id, label: v.vehicleNumber),
                Text(v.ownerName),
                Text(v.ownerPhone ?? '-'),
                Text(v.nextServiceDate ?? '-'),
                StatusChip(
                  status: v.serviceStatus,
                  daysUntilDue: v.daysUntilDue,
                ),
              ],
          ],
        ),
        const SizedBox(height: 32),
        _ChartsRow(
          left: _BarCard(
            title: 'Revenue (last 6 months)',
            items: revenueItems,
            emptyMessage: 'No revenue yet.',
          ),
          right: _BarCard(
            title: 'Services by type',
            items: typeItems,
            emptyMessage: 'No services yet.',
          ),
        ),
        const SizedBox(height: 32),
        const _SectionTitle('Recent Services'),
        const SizedBox(height: 16),
        AppDataTable(
          emptyMessage: 'No services recorded yet.',
          columns: const [
            'Vehicle Number',
            'Date',
            'Type',
            'Service Center',
            'Cost',
            'Invoice',
          ],
          rows: [
            for (final s in data.recentServices)
              [
                VehicleLink(vehicleId: s.vehicleId, label: s.vehicleNumber),
                Text(s.serviceDate),
                Text(s.serviceType),
                Text(s.serviceCenter),
                Text(formatCurrency(s.cost)),
                SendInvoiceButton(key: ValueKey(s.id), serviceId: s.id!),
              ],
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.size = 18});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: AppColors.textHeading,
        ),
      );
}

/// 5 columns on desktop, 3 on tablet, 2 on large phones, 1 on small phones.
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final w = constraints.maxWidth;
        final cols = w >= 1000 ? 5 : (w >= 700 ? 3 : (w >= 480 ? 2 : 1));
        final itemWidth = ((w - gap * (cols - 1)) / cols).floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final c in children) SizedBox(width: itemWidth, child: c),
          ],
        );
      },
    );
  }
}

class _ChartsRow extends StatelessWidget {
  const _ChartsRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 800) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 16),
              Expanded(child: right),
            ],
          );
        }
        return Column(children: [left, const SizedBox(height: 16), right]);
      },
    );
  }
}

class _BarItem {
  const _BarItem({
    required this.label,
    required this.value,
    required this.display,
  });

  final String label;
  final double value;
  final String display;
}

/// Simple horizontal bar chart made from plain widgets (no chart package yet).
class _BarCard extends StatelessWidget {
  const _BarCard({
    required this.title,
    required this.items,
    required this.emptyMessage,
  });

  final String title;
  final List<_BarItem> items;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final maxValue = items.fold<double>(0, (m, i) => math.max(m, i.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textHeading,
              ),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Text(emptyMessage)
            else
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textLabel),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            Container(
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.tableHeader,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: maxValue == 0
                                  ? 0
                                  : (item.value / maxValue).clamp(0.0, 1.0),
                              child: Container(
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 90,
                        child: Text(
                          item.display,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}