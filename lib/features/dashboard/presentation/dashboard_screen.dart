import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/core/widgets/glass_card.dart';
import 'package:vasool_pro/core/widgets/stat_card.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

final dashboardStatsProvider = FutureProvider((ref) async {
  return ref.read(dashboardRepositoryProvider).getDashboardStats();
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final statsAsync = ref.watch(dashboardStatsProvider);

    return statsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (stats) {
        return Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.dashboard,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/search'),
                      icon: const Icon(Icons.search),
                    ),
                  ],
                ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: compact ? 1.6 : 1.4,
                children: [
                  StatCard(
                    label: l10n.totalCustomers,
                    value: '${stats.totalCustomers}',
                    icon: Icons.people,
                    iconColor: AppColors.primary,
                  ),
                  StatCard(
                    label: l10n.activeLoans,
                    value: '${stats.activeLoans}',
                    icon: Icons.request_quote,
                    iconColor: AppColors.secondary,
                  ),
                  StatCard(
                    label: l10n.todayCollection,
                    value: CurrencyFormatter.format(stats.todayCollection),
                    icon: Icons.today,
                    iconColor: AppColors.success,
                  ),
                  StatCard(
                    label: l10n.outstandingAmount,
                    value: CurrencyFormatter.format(stats.outstandingAmount),
                    icon: Icons.pending_actions,
                    iconColor: AppColors.warning,
                  ),
                  StatCard(
                    label: l10n.weekCollection,
                    value: CurrencyFormatter.format(stats.weekCollection),
                    icon: Icons.date_range,
                    iconColor: AppColors.primary,
                  ),
                  StatCard(
                    label: l10n.overdueInstallments,
                    value: '${stats.overdueCount}',
                    icon: Icons.warning_amber_rounded,
                    iconColor: AppColors.error,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.collectionGrowth,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: compact ? 160 : 200,
                child: GlassCard(
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            stats.weeklyTrend.length,
                            (i) => FlSpot(
                              i.toDouble(),
                              stats.weeklyTrend[i],
                            ),
                          ),
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.primary.withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.areaPerformance,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 200,
                  child: GlassCard(
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final keys =
                                    stats.areaPerformance.keys.toList();
                                if (value.toInt() >= keys.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    keys[value.toInt()],
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: stats.areaPerformance.entries
                            .toList()
                            .asMap()
                            .entries
                            .map((e) {
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: e.value.value,
                                color: AppColors.primary,
                                width: 16,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
