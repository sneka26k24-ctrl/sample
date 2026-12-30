import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';

class ReportsScreen extends StatelessWidget {
  final AppStore store;

  const ReportsScreen({super.key, required this.store});

  String _formatNum(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Reports'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final registrations = store.registeredPeopleCount;
          final predicted = store.expectedAttendance;
          final actual = store.totalActualAttendance;
          final prepared = store.totalPreparedQuantity;
          final served = store.mealsServed;
          final leftover = store.totalLeftoverQuantity;

          final hasAnyData = registrations > 0 ||
              predicted > 0 ||
              actual > 0 ||
              prepared > 0 ||
              served > 0 ||
              leftover > 0;

          final metrics = <_ReportMetric>[
            _ReportMetric(
              label: 'Registrations',
              value: registrations.toDouble(),
              displayValue: '$registrations',
              icon: Icons.how_to_reg_rounded,
              color: AppColors.primaryGreen,
              bgColor: AppColors.softGreen,
            ),
            _ReportMetric(
              label: 'Predicted Attendance',
              value: predicted.toDouble(),
              displayValue: '$predicted',
              icon: Icons.auto_graph_rounded,
              color: AppColors.accentOrange,
              bgColor: AppColors.softOrange,
            ),
            _ReportMetric(
              label: 'Actual Attendance',
              value: actual.toDouble(),
              displayValue: '$actual',
              icon: Icons.groups_rounded,
              color: AppColors.primaryGreen,
              bgColor: AppColors.softGreen,
            ),
            _ReportMetric(
              label: 'Meals Prepared',
              value: prepared.toDouble(),
              displayValue: '$prepared',
              icon: Icons.soup_kitchen_rounded,
              color: AppColors.accentOrange,
              bgColor: AppColors.softOrange,
            ),
            _ReportMetric(
              label: 'Meals Served',
              value: served.toDouble(),
              displayValue: '$served',
              icon: Icons.room_service_rounded,
              color: AppColors.primaryGreen,
              bgColor: AppColors.softGreen,
            ),
            _ReportMetric(
              label: 'Leftover Food',
              value: leftover,
              displayValue: _formatNum(leftover),
              icon: Icons.recycling_rounded,
              color: AppColors.accentOrange,
              bgColor: AppColors.softOrange,
            ),
          ];

          final maxVal = metrics
              .map((m) => m.value)
              .fold<double>(0, (a, b) => a > b ? a : b);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // 2-column summary grid
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.25,
                children: metrics.map((m) {
                  return SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: m.bgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(m.icon, color: m.color, size: 20),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.displayValue,
                              style: textTheme.headlineMedium?.copyWith(
                                color: m.color,
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              m.label,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Visual Comparison', style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              if (!hasAnyData)
                SoftCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: AppColors.softGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bar_chart_rounded,
                          color: AppColors.primaryGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Report Data Yet',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Add registrations, attendance, meal plans, or leftovers to populate your report.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                SoftCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: metrics.map((m) {
                      final ratio = maxVal > 0 ? m.value / maxVal : 0.0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.label,
                                    style: textTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  m.displayValue,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: m.color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 10,
                                backgroundColor: AppColors.creamSurface,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(m.color),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportMetric {
  final String label;
  final double value;
  final String displayValue;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _ReportMetric({
    required this.label,
    required this.value,
    required this.displayValue,
    required this.icon,
    required this.color,
    required this.bgColor,
  });
}
