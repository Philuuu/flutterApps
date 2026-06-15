import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/blood_pressure_entry.dart';
import '../providers/blood_pressure_provider.dart';
import '../providers/theme_provider.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import 'export_screen.dart';

// Dark mode card color
const _kDarkCard = Color(0xFF141C2E);
const _kDarkBg = Color(0xFF0A0E1A);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloodPressureProvider>();
    final isGerman = Localizations.localeOf(context).languageCode == 'de';
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? _kDarkBg : const Color(0xFFF0F4FF),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(isGerman ? 'Messen' : 'Add'),
        elevation: 2,
      ),
      body: CustomScrollView(
        slivers: [
          _HeroHeader(isGerman: isGerman, provider: provider),
          SliverToBoxAdapter(
            child: _QuickStatsRow(provider: provider, isGerman: isGerman),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1565C0).withValues(alpha: isDark ? 0.25 : 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isGerman ? 'Verlauf' : 'History',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF90CAF9) : const Color(0xFF1565C0),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${provider.entries.length} ${isGerman ? 'Einträge' : 'entries'}',
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!provider.isLoaded)
            const SliverToBoxAdapter(
              child: Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              )),
            )
          else if (provider.entries.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: _EmptyState(isGerman: isGerman),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList.separated(
                itemCount: provider.entriesSorted.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 8),
                itemBuilder: (ctx, idx) {
                  final entry = provider.entriesSorted[idx];
                  return _EntryTile(
                    entry: entry,
                    isGerman: isGerman,
                    onDelete: () => provider.deleteEntry(entry.id!),
                    onEdit: () => _showAddSheet(context, existing: entry),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showAddSheet(BuildContext context, {BloodPressureEntry? existing}) {
    final latest = context.read<BloodPressureProvider>().latestEntry;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEntrySheet(existing: existing, latest: latest),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Header
// ─────────────────────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final bool isGerman;
  final BloodPressureProvider provider;

  const _HeroHeader({required this.isGerman, required this.provider});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return isGerman ? 'Guten Morgen' : 'Good morning';
    if (h < 17) return isGerman ? 'Guten Tag' : 'Good afternoon';
    return isGerman ? 'Guten Abend' : 'Good evening';
  }

  void _showInfoDialog(BuildContext context, bool isGerman) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.favorite, color: const Color(0xFF1565C0), size: 22),
            const SizedBox(width: 8),
            Text(isGerman ? 'Über diese App' : 'About this app'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            isGerman
                ? 'Blutdruck hilft Ihnen, Ihre Blutdruckmessungen einfach zu erfassen und langfristig zu beobachten.\n\n'
                    '• Messungen mit Systole, Diastole und Puls erfassen\n'
                    '• Automatische Einordnung in WHO-Kategorien\n'
                    '• Statistiken und Verlauf im Diagramm\n'
                    '• PDF-Export für den Arztbesuch\n\n'
                    'Alle Daten werden ausschließlich lokal auf Ihrem Gerät gespeichert.'
                : 'Blood Pressure helps you easily record and monitor your blood pressure measurements over time.\n\n'
                    '• Log readings with systolic, diastolic and pulse\n'
                    '• Automatic classification into WHO categories\n'
                    '• Statistics and trend charts\n'
                    '• PDF export for your doctor\n\n'
                    'All data is stored exclusively on your device.',
            style: const TextStyle(fontSize: 15, height: 1.6),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isGerman ? 'Verstanden' : 'Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latest = provider.latestEntry;

    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF42A5F5)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.favorite, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        isGerman ? 'Blutdruck' : 'Blood Pressure',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _HeaderIconButton(
                      icon: Icons.info_outline_rounded,
                      onTap: () => _showInfoDialog(context, isGerman),
                    ),
                    const SizedBox(width: 4),
                    _HeaderIconButton(
                      icon: Icons.bar_chart_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StatisticsScreen(isGerman: isGerman),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _HeaderIconButton(
                      icon: Icons.picture_as_pdf_rounded,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExportScreen(isGerman: isGerman),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _HeaderIconButton(
                      icon: Icons.settings_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Text(
                  _greeting(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isGerman ? 'Letzte Messung' : 'Latest reading',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),

                // Big reading card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: latest == null
                      ? Center(
                          child: Text(
                            isGerman ? 'Noch keine Messung' : 'No readings yet',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 16,
                            ),
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '${latest.systolic}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 52,
                                            fontWeight: FontWeight.w800,
                                            height: 1,
                                          ),
                                        ),
                                        TextSpan(
                                          text: '/${latest.diastolic}',
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.8),
                                            fontSize: 32,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: ' mmHg',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.favorite_border, color: Colors.white70, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${latest.pulse} bpm',
                                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                                      ),
                                      const SizedBox(width: 16),
                                      _CategoryChip(category: latest.category, isGerman: isGerman),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  DateFormat('dd.MM.yy').format(latest.measuredAt),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  DateFormat('HH:mm').format(latest.measuredAt),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onTap,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        padding: const EdgeInsets.all(8),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Stats Row (7-day average)
// ─────────────────────────────────────────────────────────────────────────────

class _QuickStatsRow extends StatelessWidget {
  final BloodPressureProvider provider;
  final bool isGerman;

  const _QuickStatsRow({required this.provider, required this.isGerman});

  @override
  Widget build(BuildContext context) {
    final last7 = provider.last7Days;
    if (last7.isEmpty) return const SizedBox.shrink();
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    final avgSys = last7.map((e) => e.systolic).reduce((a, b) => a + b) / last7.length;
    final avgDia = last7.map((e) => e.diastolic).reduce((a, b) => a + b) / last7.length;
    final avgPul = last7.map((e) => e.pulse).reduce((a, b) => a + b) / last7.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? _kDarkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _StatCell(
                label: isGerman ? 'Ø Systole\n7 Tage' : 'Avg Systolic\n7 days',
                value: '${avgSys.round()}',
                unit: 'mmHg',
                color: _systolicColor(avgSys.round()),
                isDark: isDark,
              ),
            ),
            _StatDivider(isDark: isDark),
            Expanded(
              child: _StatCell(
                label: isGerman ? 'Ø Diastole\n7 Tage' : 'Avg Diastolic\n7 days',
                value: '${avgDia.round()}',
                unit: 'mmHg',
                color: _diastolicColor(avgDia.round()),
                isDark: isDark,
              ),
            ),
            _StatDivider(isDark: isDark),
            Expanded(
              child: _StatCell(
                label: isGerman ? 'Ø Puls\n7 Tage' : 'Avg Pulse\n7 days',
                value: '${avgPul.round()}',
                unit: 'bpm',
                color: const Color(0xFF7B1FA2),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _systolicColor(int val) {
    if (val < 120) return const Color(0xFF2E7D32);
    if (val < 140) return const Color(0xFFF57F17);
    return const Color(0xFFC62828);
  }

  Color _diastolicColor(int val) {
    if (val < 80) return const Color(0xFF2E7D32);
    if (val < 90) return const Color(0xFFF57F17);
    return const Color(0xFFC62828);
  }
}

class _StatDivider extends StatelessWidget {
  final bool isDark;
  const _StatDivider({required this.isDark});

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 48,
        color: isDark ? Colors.white12 : Colors.grey.shade200,
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;
  final bool isDark;

  const _StatCell({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
              ),
              TextSpan(
                text: '\n$unit',
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Entry Tile
// ─────────────────────────────────────────────────────────────────────────────

class _EntryTile extends StatelessWidget {
  final BloodPressureEntry entry;
  final bool isGerman;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _EntryTile({
    required this.entry,
    required this.isGerman,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final catColor = _categoryColor(entry.category);

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? _kDarkCard : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade100,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 48,
                decoration: BoxDecoration(
                  color: catColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${entry.systolic}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: _systolicColor(entry.systolic),
                                ),
                              ),
                              TextSpan(
                                text: '/${entry.diastolic}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                ),
                              ),
                              TextSpan(
                                text: ' mmHg',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.grey.shade500 : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _CategoryChip(category: entry.category, isGerman: isGerman, small: true),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 12,
                          color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${entry.pulse} bpm',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                        if (entry.note != null && entry.note!.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Icon(Icons.notes, size: 12, color: Colors.grey.shade400),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              entry.note!,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DateFormat('dd.MM.yy').format(entry.measuredAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    DateFormat('HH:mm').format(entry.measuredAt),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _categoryColor(BpCategory cat) {
    switch (cat) {
      case BpCategory.optimal: return const Color(0xFF2E7D32);
      case BpCategory.normal: return const Color(0xFF558B2F);
      case BpCategory.highNormal: return const Color(0xFFF57F17);
      case BpCategory.grade1: return const Color(0xFFE65100);
      case BpCategory.grade2: return const Color(0xFFB71C1C);
      case BpCategory.grade3: return const Color(0xFF880E4F);
    }
  }

  Color _systolicColor(int val) {
    if (val < 120) return const Color(0xFF1B5E20);
    if (val < 140) return const Color(0xFFE65100);
    return const Color(0xFFC62828);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Chip
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  final BpCategory category;
  final bool isGerman;
  final bool small;

  const _CategoryChip({
    required this.category,
    required this.isGerman,
    this.small = false,
  });

  Color get _color {
    switch (category) {
      case BpCategory.optimal: return const Color(0xFF2E7D32);
      case BpCategory.normal: return const Color(0xFF558B2F);
      case BpCategory.highNormal: return const Color(0xFFF57F17);
      case BpCategory.grade1: return const Color(0xFFE65100);
      case BpCategory.grade2: return const Color(0xFFB71C1C);
      case BpCategory.grade3: return const Color(0xFF880E4F);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 8, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        category.label(isGerman),
        style: TextStyle(
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool isGerman;

  const _EmptyState({required this.isGerman});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? _kDarkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.shade100,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite, color: Color(0xFF1565C0), size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            isGerman ? 'Erste Messung hinzufügen' : 'Add your first reading',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : null,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isGerman
                ? 'Tippe auf „Messen", um deinen Blutdruck einzutragen.'
                : 'Tap "Add" to log your blood pressure.',
            style: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add / Edit Entry Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _AddEntrySheet extends StatefulWidget {
  final BloodPressureEntry? existing;
  final BloodPressureEntry? latest;

  const _AddEntrySheet({this.existing, this.latest});

  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  static const _sysMin = 60;
  static const _sysMax = 250;
  static const _diaMin = 40;
  static const _diaMax = 180;
  static const _pulMin = 30;
  static const _pulMax = 220;

  late final FixedExtentScrollController _sysCtrl;
  late final FixedExtentScrollController _diaCtrl;
  late final FixedExtentScrollController _pulCtrl;
  late final TextEditingController _note;
  late DateTime _selectedDateTime;

  late int _sys;
  late int _dia;
  late int _pul;

  @override
  void initState() {
    super.initState();
    final e = widget.existing ?? widget.latest;
    _sys = e?.systolic ?? 120;
    _dia = e?.diastolic ?? 80;
    _pul = e?.pulse ?? 70;
    _note = TextEditingController(text: widget.existing?.note ?? '');
    _selectedDateTime = widget.existing?.measuredAt ?? DateTime.now();

    _sysCtrl = FixedExtentScrollController(initialItem: _sys - _sysMin);
    _diaCtrl = FixedExtentScrollController(initialItem: _dia - _diaMin);
    _pulCtrl = FixedExtentScrollController(initialItem: _pul - _pulMin);
  }

  @override
  void dispose() {
    _sysCtrl.dispose();
    _diaCtrl.dispose();
    _pulCtrl.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.existing != null;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (time == null) return;
    setState(() {
      _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    final entry = BloodPressureEntry(
      id: widget.existing?.id,
      systolic: _sys,
      diastolic: _dia,
      pulse: _pul,
      measuredAt: _selectedDateTime,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );

    final provider = context.read<BloodPressureProvider>();
    if (_isEditing) {
      await provider.updateEntry(entry);
    } else {
      await provider.addEntry(entry);
    }

    HapticFeedback.mediumImpact();
    if (mounted) Navigator.of(context).pop();
  }

  Widget _picker({
    required String label,
    required String unit,
    required int min,
    required int max,
    required int value,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onChanged,
    required bool isDark,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : null,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2A3E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 60,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                CupertinoPicker(
                  scrollController: controller,
                  itemExtent: 40,
                  selectionOverlay: const SizedBox.shrink(),
                  onSelectedItemChanged: onChanged,
                  children: [
                    for (int i = min; i <= max; i++)
                      Center(
                        child: Text(
                          '$i',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGerman = Localizations.localeOf(context).languageCode == 'de';
    final cs = Theme.of(context).colorScheme;
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? _kDarkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade600 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Text(
                  _isEditing
                      ? (isGerman ? 'Messung bearbeiten' : 'Edit reading')
                      : (isGerman ? 'Neue Messung' : 'New reading'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : null,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close, color: isDark ? Colors.grey.shade400 : null),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Cupertino pickers
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _picker(
                  label: isGerman ? 'Systole' : 'Systolic',
                  unit: 'mmHg',
                  min: _sysMin,
                  max: _sysMax,
                  value: _sys,
                  controller: _sysCtrl,
                  onChanged: (i) => _sys = _sysMin + i,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _picker(
                  label: isGerman ? 'Diastole' : 'Diastolic',
                  unit: 'mmHg',
                  min: _diaMin,
                  max: _diaMax,
                  value: _dia,
                  controller: _diaCtrl,
                  onChanged: (i) => _dia = _diaMin + i,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _picker(
                  label: isGerman ? 'Puls' : 'Pulse',
                  unit: 'bpm',
                  min: _pulMin,
                  max: _pulMax,
                  value: _pul,
                  controller: _pulCtrl,
                  onChanged: (i) => _pul = _pulMin + i,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Date/Time
            GestureDetector(
              onTap: _pickDateTime,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2A3E) : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: cs.primary, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      DateFormat('dd.MM.yyyy  HH:mm').format(_selectedDateTime),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: isDark ? Colors.white : null,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.edit_outlined,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Note
            TextField(
              controller: _note,
              style: TextStyle(color: isDark ? Colors.white : null),
              decoration: InputDecoration(
                labelText: isGerman ? 'Notiz (optional)' : 'Note (optional)',
                labelStyle: TextStyle(color: isDark ? Colors.grey.shade400 : null),
                prefixIcon: Icon(
                  Icons.notes,
                  color: isDark ? Colors.grey.shade400 : null,
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF1E2A3E) : Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: cs.primary, width: 2),
                ),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  _isEditing
                      ? (isGerman ? 'Speichern' : 'Save')
                      : (isGerman ? 'Eintragen' : 'Add'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
