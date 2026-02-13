import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/dashboard_stats.dart';
import '../../providers/service_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/calculations.dart';
import '../../widgets/app_card.dart';
import '../../widgets/loading_spinner.dart';

final _dashboardStatsProvider =
    FutureProvider.autoDispose<DashboardStats>((ref) {
  return ref.watch(supabaseServiceProvider).getDashboardStats();
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(_dashboardStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📊 Dashboard สถิติภาพรวม'),
            Text('รพ.สต.มะตูม | ระบบแบบฟอร์มครอบครัวสุขภาพดี',
                style: TextStyle(fontSize: 11, color: AppTheme.slate500)),
          ],
        ),
      ),
      body: statsAsync.when(
        loading: () => const LoadingSpinner(message: 'กำลังโหลดข้อมูล...'),
        error: (e, _) => Center(child: Text('เกิดข้อผิดพลาด: $e')),
        data: (stats) => RefreshIndicator(
          onRefresh: () => ref.refresh(_dashboardStatsProvider.future),
          child: _DashboardBody(stats: stats),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final DashboardStats stats;
  const _DashboardBody({required this.stats});

  @override
  Widget build(BuildContext context) {
    final totalPassed = stats.byAgeGroup.fold<int>(0, (s, g) => s + g.passed);
    final totalFailed = stats.byAgeGroup.fold<int>(0, (s, g) => s + g.failed);
    final notSurveyed = stats.totalResidents - stats.surveyedCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Overview
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('📈 ภาพรวมการสำรวจ',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800)),
              const SizedBox(height: 16),
              Row(
                children: [
                  _overviewStat(
                      '${stats.totalResidents}', 'ประชากรทั้งหมด',
                      [AppTheme.teal500, const Color(0xFF06B6D4)]),
                  _overviewStat(
                      '${stats.surveyedCount}', 'บันทึกแล้ว',
                      [AppTheme.purple500, AppTheme.pink500]),
                  _overviewStat(
                      '${stats.coveragePercent}%', 'ความครอบคลุม',
                      [AppTheme.green500, const Color(0xFF10B981)]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ความคืบหน้าการสำรวจ',
                      style:
                          TextStyle(fontSize: 13, color: AppTheme.slate600)),
                  Text('${stats.surveyedCount}/${stats.totalResidents} คน',
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.slate600)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: stats.totalResidents > 0
                      ? stats.surveyedCount / stats.totalResidents
                      : 0,
                  minHeight: 12,
                  backgroundColor: AppTheme.slate200,
                  color: AppTheme.teal500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Pie charts row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Survey result pie
            Expanded(
              child: AppCard(
                child: Column(
                  children: [
                    const Text('🥧 ผลสำรวจรายคน',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppTheme.slate800),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 140,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 28,
                          sections: [
                            PieChartSectionData(
                              value: totalPassed.toDouble(),
                              color: AppTheme.green500,
                              title: '$totalPassed',
                              titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                              radius: 32,
                            ),
                            PieChartSectionData(
                              value: totalFailed.toDouble(),
                              color: AppTheme.red500,
                              title: '$totalFailed',
                              titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                              radius: 32,
                            ),
                            PieChartSectionData(
                              value: notSurveyed.toDouble().clamp(0, double.infinity),
                              color: AppTheme.slate400,
                              title: '$notSurveyed',
                              titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                              radius: 32,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _pieLegend([
                      (AppTheme.green500, 'ผ่าน'),
                      (AppTheme.red500, 'ไม่ผ่าน'),
                      (AppTheme.slate400, 'ยังไม่สำรวจ'),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Age group pie
            Expanded(
              child: AppCard(
                child: Column(
                  children: [
                    const Text('👥 ประชากรตามกลุ่มวัย',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppTheme.slate800),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 140,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 28,
                          sections: stats.byAgeGroup.map((g) {
                            return PieChartSectionData(
                              value: g.total.toDouble(),
                              color: AppTheme.ageGroupColor(g.ageGroup),
                              title: '${g.total}',
                              titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                              radius: 32,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _pieLegend(stats.byAgeGroup
                        .map((g) => (
                              AppTheme.ageGroupColor(g.ageGroup),
                              g.ageGroup
                            ))
                        .toList()),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Village bar chart
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('📊 อัตราผ่านเกณฑ์รายหมู่บ้าน',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: AppTheme.slate800)),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 100,
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final v = stats.byVillage[groupIndex];
                          return BarTooltipItem(
                            'ม.${v.villageNo}: ${v.passedPercent}%',
                            const TextStyle(
                                color: Colors.white, fontSize: 12),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx >= stats.byVillage.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'ม.${stats.byVillage[idx].villageNo}',
                                style: const TextStyle(
                                    fontSize: 11, color: AppTheme.slate600),
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 32,
                          getTitlesWidget: (value, meta) {
                            if (value % 25 != 0) {
                              return const SizedBox.shrink();
                            }
                            return Text('${value.toInt()}%',
                                style: const TextStyle(
                                    fontSize: 10, color: AppTheme.slate500));
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 25,
                      getDrawingHorizontalLine: (value) {
                        return const FlLine(
                          color: AppTheme.slate200,
                          strokeWidth: 1,
                        );
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        HorizontalLine(
                          y: 30,
                          color: const Color(0xFFF97316),
                          strokeWidth: 2,
                          dashArray: [6, 4],
                          label: HorizontalLineLabel(
                            show: true,
                            labelResolver: (_) => 'เกณฑ์ 30%',
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFFF97316)),
                          ),
                        ),
                      ],
                    ),
                    barGroups: stats.byVillage.asMap().entries.map((entry) {
                      final v = entry.value;
                      return BarChartGroupData(
                        x: entry.key,
                        barRods: [
                          BarChartRodData(
                            toY: v.passedPercent.toDouble(),
                            color: v.passedPercent >= 30
                                ? AppTheme.green500
                                : AppTheme.red500,
                            width: 24,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4)),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Age group stats table
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('📊 สถิติแยกตามกลุ่มอายุ',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 16,
                  headingRowColor:
                      WidgetStateProperty.all(AppTheme.slate100),
                  columns: const [
                    DataColumn(label: Text('กลุ่มอายุ')),
                    DataColumn(label: Text('ทั้งหมด'), numeric: true),
                    DataColumn(label: Text('ผ่าน'), numeric: true),
                    DataColumn(label: Text('ไม่ผ่าน'), numeric: true),
                    DataColumn(label: Text('ผ่าน(%)'), numeric: true),
                  ],
                  rows: stats.byAgeGroup.map((g) {
                    return DataRow(cells: [
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppTheme.ageGroupColor(g.ageGroup),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(getAgeGroupLabel(g.ageGroup),
                              style: const TextStyle(fontSize: 13)),
                        ],
                      )),
                      DataCell(Text('${g.total}')),
                      DataCell(Text('${g.passed}',
                          style:
                              const TextStyle(color: AppTheme.green500))),
                      DataCell(Text('${g.failed}',
                          style:
                              const TextStyle(color: AppTheme.red500))),
                      DataCell(Text('${g.passedPercent}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: g.passedPercent >= 80
                                ? AppTheme.green500
                                : g.passedPercent >= 50
                                    ? AppTheme.amber500
                                    : AppTheme.red500,
                          ))),
                    ]);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Village stats table
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🏘️ สถิติแยกรายหมู่บ้าน',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 16,
                  headingRowColor:
                      WidgetStateProperty.all(AppTheme.slate100),
                  columns: const [
                    DataColumn(label: Text('หมู่')),
                    DataColumn(label: Text('บ้าน'), numeric: true),
                    DataColumn(label: Text('สำรวจ'), numeric: true),
                    DataColumn(label: Text('ผ่าน'), numeric: true),
                    DataColumn(label: Text('ไม่ผ่าน'), numeric: true),
                    DataColumn(label: Text('ผ่าน(%)'), numeric: true),
                  ],
                  rows: stats.byVillage.map((v) {
                    return DataRow(cells: [
                      DataCell(Text('🏠 ม.${v.villageNo}')),
                      DataCell(Text('${v.totalHouses}')),
                      DataCell(Text('${v.surveyedHouses}')),
                      DataCell(Text('${v.passedHouses}',
                          style:
                              const TextStyle(color: AppTheme.green500))),
                      DataCell(Text('${v.failedHouses}',
                          style:
                              const TextStyle(color: AppTheme.red500))),
                      DataCell(Text('${v.passedPercent}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: v.passedPercent >= 80
                                ? AppTheme.green500
                                : v.passedPercent >= 50
                                    ? AppTheme.amber500
                                    : AppTheme.red500,
                          ))),
                    ]);
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _overviewStat(String value, String label, List<Color> colors) {
    return Expanded(
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                LinearGradient(colors: colors).createShader(bounds),
            child: Text(value,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: AppTheme.slate500)),
        ],
      ),
    );
  }

  Widget _pieLegend(List<(Color, String)> items) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: items.map((item) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: item.$1,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 4),
            Text(item.$2,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.slate600)),
          ],
        );
      }).toList(),
    );
  }
}
