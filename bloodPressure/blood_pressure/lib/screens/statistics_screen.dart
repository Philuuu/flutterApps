import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/blood_pressure_entry.dart';
import '../providers/blood_pressure_provider.dart';
import '../providers/theme_provider.dart';

const _kDarkCard = Color(0xFF141C2E);
const _kDarkBg = Color(0xFF0A0E1A);

enum _Period { week, month, threeMonths }

class StatisticsScreen extends StatefulWidget {
  final bool isGerman;

  const StatisticsScreen({super.key, required this.isGerman});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  _Period _period = _Period.month;

  DateTime get _from {
    final now = DateTime.now();
    switch (_period) {
      case _Period.week:
        return now.subtract(const Duration(days: 7));
      case _Period.month:
        return now.subtract(const Duration(days: 30));
      case _Period.threeMonths:
        return now.subtract(const Duration(days: 90));
    }
  }

  String _periodLabel(_Period p) {
    switch (p) {
      case _Period.week:
        return widget.isGerman ? '7 Tage' : '7 days';
      case _Period.month:
        return widget.isGerman ? '30 Tage' : '30 days';
      case _Period.threeMonths:
        return widget.isGerman ? '3 Monate' : '3 months';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloodPressureProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final entries = provider.entriesForPeriod(_from, DateTime.now());

    return Scaffold(
      backgroundColor: isDark ? _kDarkBg : const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: Text(
          widget.isGerman ? 'Statistiken' : 'Statistics',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0D47A1),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Period selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? _kDarkCard : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: _Period.values.map((p) {
                final selected = p == _period;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _period = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFF1565C0) : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        _periodLabel(p),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          if (entries.isEmpty)
            _NoDataCard(isGerman: widget.isGerman, isDark: isDark)
          else ...[
            _AverageSummaryCard(entries: entries, isGerman: widget.isGerman),
            const SizedBox(height: 16),
            _BpLineChart(entries: entries, isGerman: widget.isGerman, isDark: isDark),
            const SizedBox(height: 16),
            _CategoryDistributionCard(entries: entries, isGerman: widget.isGerman, isDark: isDark),
            const SizedBox(height: 16),
            _BpReferenceCard(isGerman: widget.isGerman, isDark: isDark),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Average Summary Card
// ─────────────────────────────────────────────────────────────────────────────

class _AverageSummaryCard extends StatelessWidget {
  final List<BloodPressureEntry> entries;
  final bool isGerman;

  const _AverageSummaryCard({required this.entries, required this.isGerman});

  @override
  Widget build(BuildContext context) {
    final avgSys = entries.map((e) => e.systolic).reduce((a, b) => a + b) / entries.length;
    final avgDia = entries.map((e) => e.diastolic).reduce((a, b) => a + b) / entries.length;
    final avgPul = entries.map((e) => e.pulse).reduce((a, b) => a + b) / entries.length;
    final maxSys = entries.map((e) => e.systolic).reduce((a, b) => a > b ? a : b);
    final minSys = entries.map((e) => e.systolic).reduce((a, b) => a < b ? a : b);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isGerman ? 'Durchschnitt' : 'Average',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _WhiteStatCell(
                  label: isGerman ? 'Systole' : 'Systolic',
                  value: '${avgSys.round()}',
                  unit: 'mmHg',
                ),
              ),
              Container(width: 1, height: 50, color: Colors.white24),
              Expanded(
                child: _WhiteStatCell(
                  label: isGerman ? 'Diastole' : 'Diastolic',
                  value: '${avgDia.round()}',
                  unit: 'mmHg',
                ),
              ),
              Container(width: 1, height: 50, color: Colors.white24),
              Expanded(
                child: _WhiteStatCell(
                  label: isGerman ? 'Puls' : 'Pulse',
                  value: '${avgPul.round()}',
                  unit: 'bpm',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MinMaxLabel(
                label: isGerman ? 'Max Systole' : 'Max Systolic',
                value: '$maxSys mmHg',
              ),
              _MinMaxLabel(
                label: isGerman ? 'Min Systole' : 'Min Systolic',
                value: '$minSys mmHg',
              ),
              _MinMaxLabel(
                label: isGerman ? 'Messungen' : 'Readings',
                value: '${entries.length}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WhiteStatCell extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _WhiteStatCell({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        Text(unit, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
      ],
    );
  }
}

class _MinMaxLabel extends StatelessWidget {
  final String label;
  final String value;

  const _MinMaxLabel({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Line Chart
// ─────────────────────────────────────────────────────────────────────────────

class _BpLineChart extends StatelessWidget {
  final List<BloodPressureEntry> entries;
  final bool isGerman;
  final bool isDark;

  const _BpLineChart({required this.entries, required this.isGerman, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final data = entries.length > 30 ? entries.sublist(entries.length - 30) : entries;

    final sysSpots = data.asMap().entries.map((e) =>
        FlSpot(e.key.toDouble(), e.value.systolic.toDouble())).toList();
    final diaSpots = data.asMap().entries.map((e) =>
        FlSpot(e.key.toDouble(), e.value.diastolic.toDouble())).toList();

    final allVals = data.expand((e) => [e.systolic, e.diastolic]).toList();
    final minY = (allVals.reduce((a, b) => a < b ? a : b) - 10).clamp(40, 200).toDouble();
    final maxY = (allVals.reduce((a, b) => a > b ? a : b) + 10).clamp(80, 250).toDouble();

    final gridColor = isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade100;
    final axisTextColor = isDark ? Colors.grey.shade500 : Colors.grey.shade400;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? _kDarkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isGerman ? 'Verlauf (Systole / Diastole)' : 'Trend (Systolic / Diastolic)',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: isDark ? Colors.white : null,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _LegendDot(color: const Color(0xFF1565C0)),
              const SizedBox(width: 4),
              Text(isGerman ? 'Systole' : 'Systolic',
                  style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
              const SizedBox(width: 12),
              _LegendDot(color: const Color(0xFF42A5F5)),
              const SizedBox(width: 4),
              Text(isGerman ? 'Diastole' : 'Diastolic',
                  style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: FlGridData(
                  drawHorizontalLine: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (_) => FlLine(color: gridColor, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 20,
                      getTitlesWidget: (val, _) => Text(
                        '${val.toInt()}',
                        style: TextStyle(fontSize: 10, color: axisTextColor),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: data.length <= 10,
                      reservedSize: 24,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                        return Text(
                          DateFormat('dd.MM').format(data[idx].measuredAt),
                          style: TextStyle(fontSize: 9, color: axisTextColor),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: sysSpots,
                    isCurved: true,
                    color: const Color(0xFF1565C0),
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: data.length <= 15,
                      getDotPainter: (p, d, bar, i) => FlDotCirclePainter(
                        radius: 3,
                        color: const Color(0xFF1565C0),
                        strokeWidth: 0,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF1565C0).withValues(alpha: isDark ? 0.1 : 0.06),
                    ),
                  ),
                  LineChartBarData(
                    spots: diaSpots,
                    isCurved: true,
                    color: const Color(0xFF42A5F5),
                    barWidth: 2,
                    dotData: FlDotData(
                      show: data.length <= 15,
                      getDotPainter: (p, d, bar, i) => FlDotCirclePainter(
                        radius: 3,
                        color: const Color(0xFF42A5F5),
                        strokeWidth: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;

  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Distribution
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryDistributionCard extends StatelessWidget {
  final List<BloodPressureEntry> entries;
  final bool isGerman;
  final bool isDark;

  const _CategoryDistributionCard({
    required this.entries,
    required this.isGerman,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final counts = <BpCategory, int>{};
    for (final e in entries) {
      counts[e.category] = (counts[e.category] ?? 0) + 1;
    }

    final colors = {
      BpCategory.optimal: const Color(0xFF2E7D32),
      BpCategory.normal: const Color(0xFF558B2F),
      BpCategory.highNormal: const Color(0xFFF57F17),
      BpCategory.grade1: const Color(0xFFE65100),
      BpCategory.grade2: const Color(0xFFB71C1C),
      BpCategory.grade3: const Color(0xFF880E4F),
    };

    final nonEmpty = counts.entries.where((e) => e.value > 0).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? _kDarkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isGerman ? 'Kategorienverteilung' : 'Category Distribution',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: isDark ? Colors.white : null,
            ),
          ),
          const SizedBox(height: 14),
          ...nonEmpty.map((e) {
            final pct = e.value / entries.length;
            final color = colors[e.key]!;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      e.key.label(isGerman),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 10,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${e.value}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reference Card
// ─────────────────────────────────────────────────────────────────────────────

class _BpReferenceCard extends StatelessWidget {
  final bool isGerman;
  final bool isDark;

  const _BpReferenceCard({required this.isGerman, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final rows = [
      _RefRow(isGerman ? 'Optimal' : 'Optimal', '< 120', '< 80', const Color(0xFF2E7D32)),
      _RefRow(isGerman ? 'Normal' : 'Normal', '120–129', '80–84', const Color(0xFF558B2F)),
      _RefRow(isGerman ? 'Hoch-Normal' : 'High-Normal', '130–139', '85–89', const Color(0xFFF57F17)),
      _RefRow(isGerman ? 'Grad 1' : 'Grade 1', '140–159', '90–99', const Color(0xFFE65100)),
      _RefRow(isGerman ? 'Grad 2' : 'Grade 2', '160–179', '100–109', const Color(0xFFB71C1C)),
      _RefRow(isGerman ? 'Grad 3' : 'Grade 3', '≥ 180', '≥ 110', const Color(0xFF880E4F)),
    ];

    final headerRowColor = isDark ? const Color(0xFF1E2A3E) : Colors.grey.shade50;
    final headerTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final bodyTextColor = isDark ? Colors.grey.shade300 : null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? _kDarkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: Color(0xFF1565C0)),
              const SizedBox(width: 6),
              Text(
                isGerman ? 'Referenzwerte (ESH/ESC)' : 'Reference values (ESH/ESC)',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: isDark ? Colors.white : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: headerRowColor),
                children: [
                  _tableHeader(isGerman ? 'Kategorie' : 'Category', headerTextColor),
                  _tableHeader(isGerman ? 'Systole' : 'Systolic', headerTextColor),
                  _tableHeader(isGerman ? 'Diastole' : 'Diastolic', headerTextColor),
                ],
              ),
              ...rows.map((r) => TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                        child: Text(r.label,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: r.color)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                        child: Text(r.sys, style: TextStyle(fontSize: 12, color: bodyTextColor)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                        child: Text(r.dia, style: TextStyle(fontSize: 12, color: bodyTextColor)),
                      ),
                    ],
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isGerman
                ? 'Kein Ersatz für ärztliche Beratung.'
                : 'Not a substitute for medical advice.',
            style: TextStyle(fontSize: 10, color: isDark ? Colors.grey.shade500 : Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String text, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );
}

class _RefRow {
  final String label;
  final String sys;
  final String dia;
  final Color color;

  const _RefRow(this.label, this.sys, this.dia, this.color);
}

class _NoDataCard extends StatelessWidget {
  final bool isGerman;
  final bool isDark;

  const _NoDataCard({required this.isGerman, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? _kDarkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.bar_chart, size: 48, color: isDark ? Colors.grey.shade600 : Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            isGerman ? 'Keine Daten für diesen Zeitraum' : 'No data for this period',
            style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
