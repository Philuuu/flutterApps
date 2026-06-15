import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/blood_pressure_provider.dart';
import '../providers/theme_provider.dart';
import '../services/export_service.dart';

const _kDarkCard = Color(0xFF141C2E);
const _kDarkBg = Color(0xFF0A0E1A);

class ExportScreen extends StatefulWidget {
  final bool isGerman;

  const ExportScreen({super.key, required this.isGerman});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTime _from = DateTime.now().subtract(const Duration(days: 30));
  DateTime _to = DateTime.now();
  bool _isExporting = false;

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = DateTime(picked.year, picked.month, picked.day);
      } else {
        _to = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
      }
    });
  }

  void _setPreset(int days) {
    setState(() {
      _to = DateTime.now();
      _from = DateTime.now().subtract(Duration(days: days));
    });
  }

  Future<void> _export() async {
    final provider = context.read<BloodPressureProvider>();
    final entries = provider.entriesForPeriod(_from, _to);

    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          widget.isGerman
              ? 'Keine Messungen in diesem Zeitraum.'
              : 'No readings in this period.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    setState(() => _isExporting = true);
    try {
      await ExportService.exportToPdf(
        entries: entries,
        isGerman: widget.isGerman,
        from: _from,
        to: _to,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloodPressureProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final entries = provider.entriesForPeriod(_from, _to);
    final dateFormat = DateFormat('dd.MM.yyyy');
    final cs = Theme.of(context).colorScheme;
    final g = widget.isGerman;

    return Scaffold(
      backgroundColor: isDark ? _kDarkBg : const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: Text(
          g ? 'Arzt-Export' : 'Doctor Export',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0D47A1),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Info card — gradient stays the same in dark mode
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.white, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g ? 'PDF für den Arzt erstellen' : 'Create PDF for your doctor',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        g
                            ? 'Wähle einen Zeitraum und exportiere deine Messungen als übersichtliches PDF.'
                            : 'Select a period and export your readings as a clear PDF report.',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick presets
          Text(
            g ? 'Schnellauswahl' : 'Quick select',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: isDark ? Colors.white : null,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _PresetChip(label: g ? '7 Tage' : '7 days', onTap: () => _setPreset(7), isDark: isDark),
              _PresetChip(label: g ? '30 Tage' : '30 days', onTap: () => _setPreset(30), isDark: isDark),
              _PresetChip(label: g ? '3 Monate' : '3 months', onTap: () => _setPreset(90), isDark: isDark),
              _PresetChip(label: g ? '6 Monate' : '6 months', onTap: () => _setPreset(180), isDark: isDark),
              _PresetChip(label: g ? '1 Jahr' : '1 year', onTap: () => _setPreset(365), isDark: isDark),
            ],
          ),
          const SizedBox(height: 20),

          // Custom date range
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? _kDarkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  g ? 'Eigener Zeitraum' : 'Custom period',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : null,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _DatePickerField(
                        label: g ? 'Von' : 'From',
                        value: dateFormat.format(_from),
                        onTap: () => _pickDate(isFrom: true),
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DatePickerField(
                        label: g ? 'Bis' : 'To',
                        value: dateFormat.format(_to),
                        onTap: () => _pickDate(isFrom: false),
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? _kDarkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.list_alt, color: cs.primary, size: 20),
                ),
                const SizedBox(width: 14),
                Text(
                  g
                      ? '${entries.length} Messungen im gewählten Zeitraum'
                      : '${entries.length} readings in selected period',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Export button
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isExporting ? null : _export,
              icon: _isExporting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.picture_as_pdf),
              label: Text(
                g ? 'PDF erstellen & teilen' : 'Create & share PDF',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _PresetChip({required this.label, required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(color: isDark ? Colors.grey.shade300 : null),
      ),
      onPressed: onTap,
      backgroundColor: isDark ? _kDarkCard : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.grey.shade200,
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool isDark;

  const _DatePickerField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade300 : null,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2A3E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
