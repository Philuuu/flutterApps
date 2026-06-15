import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/legal_texts.dart';
import '../providers/blood_pressure_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final cs = Theme.of(context).colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isEnglish ? 'Settings' : 'Einstellungen',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF0D47A1),
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : const Color(0xFF0D47A1)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(
            title: isEnglish ? 'General' : 'Allgemein',
            icon: Icons.settings_outlined,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.language,
                title: isEnglish ? 'Language' : 'Sprache',
                subtitle: isEnglish ? 'English / Deutsch' : 'Deutsch / English',
                onTap: () => _showLanguageDialog(context, isEnglish),
                isDark: isDark,
              ),
              Divider(height: 1, color: isDark ? Colors.white12 : null),
              _SettingsTile(
                icon: Icons.dark_mode_outlined,
                title: isEnglish ? 'Dark Mode' : 'Dunkelmodus',
                subtitle: isEnglish
                    ? 'Switch to dark theme'
                    : 'Zum dunklen Design wechseln',
                trailing: Switch(
                  value: isDark,
                  onChanged: (v) => themeProvider.setDarkMode(v),
                  activeTrackColor: cs.primary,
                ),
                isDark: isDark,
              ),
              Divider(height: 1, color: isDark ? Colors.white12 : null),
              _SettingsTile(
                icon: Icons.delete_outline,
                title: isEnglish ? 'Reset Data' : 'Daten zurücksetzen',
                subtitle: isEnglish ? 'Clear all measurements' : 'Alle Messungen löschen',
                onTap: () => _showResetDialog(context, isEnglish),
                isDestructive: true,
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          _SectionHeader(
            title: isEnglish ? 'Health & Safety' : 'Gesundheit & Sicherheit',
            icon: Icons.health_and_safety_outlined,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.medical_information_outlined,
                title: isEnglish ? 'Health Notice' : 'Gesundheitshinweise',
                subtitle: isEnglish ? 'Important information' : 'Wichtige Informationen',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const _HealthNoticePage()),
                ),
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          _SectionHeader(
            title: isEnglish ? 'Legal' : 'Rechtliches',
            icon: Icons.gavel_outlined,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: isEnglish ? 'Privacy Policy' : 'Datenschutzerklärung',
                subtitle: isEnglish
                    ? 'How we handle your data'
                    : 'Wie wir Ihre Daten behandeln',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const _PrivacyPolicyPage()),
                ),
                isDark: isDark,
              ),
              Divider(height: 1, color: isDark ? Colors.white12 : null),
              _SettingsTile(
                icon: Icons.info_outline,
                title: isEnglish ? 'Imprint' : 'Impressum',
                subtitle: isEnglish ? 'Legal information' : 'Rechtliche Informationen',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const _ImprintPage()),
                ),
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          Center(
            child: Column(
              children: [
                Text(
                  isEnglish ? 'Blood Pressure' : 'Blutdruck',
                  style: TextStyle(
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, bool isEnglish) {
    final languageProvider = context.read<LanguageProvider>();
    final currentLocale = languageProvider.locale.languageCode;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEnglish ? 'Language' : 'Sprache'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageOption(
              flag: '🇩🇪',
              language: 'Deutsch',
              isSelected: currentLocale == 'de',
              onTap: () {
                languageProvider.setGerman();
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            _LanguageOption(
              flag: '🇬🇧',
              language: 'English',
              isSelected: currentLocale == 'en',
              onTap: () {
                languageProvider.setEnglish();
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEnglish ? 'Cancel' : 'Abbrechen'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, bool isEnglish) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEnglish ? 'Reset Data?' : 'Daten zurücksetzen?'),
        content: Text(
          isEnglish
              ? 'This will delete all your measurements. This action cannot be undone.'
              : 'Dies löscht alle Ihre Messungen. Diese Aktion kann nicht rückgängig gemacht werden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEnglish ? 'Cancel' : 'Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<BloodPressureProvider>().clearAll();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEnglish
                          ? '✓ All data has been deleted'
                          : '✓ Alle Daten wurden gelöscht',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Text(isEnglish ? 'Reset' : 'Zurücksetzen'),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// HELPERS
// =============================================================================

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isDark;

  const _SectionHeader({required this.title, required this.icon, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    final color = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;

  const _SettingsCard({required this.children, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141C2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isDestructive;
  final bool isDark;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Colors.red
        : (isDark ? Colors.white : const Color(0xFF0D47A1));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (isDestructive
                        ? Colors.red
                        : Theme.of(context).colorScheme.primary)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isDestructive ? Colors.red : Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: isSelected ? cs.primaryContainer : Colors.grey.shade100,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  language,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? cs.onPrimaryContainer : Colors.black87,
                  ),
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: cs.primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// LEGAL PAGES
// =============================================================================

class _HealthNoticePage extends StatelessWidget {
  const _HealthNoticePage();

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0D47A1),
        title: Text(isEnglish ? 'Health Notice' : 'Gesundheitshinweise'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141C2E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.medical_information,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                isEnglish
                    ? 'Important Health Information'
                    : 'Wichtige Gesundheitsinformationen',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEnglish
                    ? '''This app is designed to help you track and monitor your blood pressure measurements over time. It is intended for informational and self-monitoring purposes only.

Please note:
• This app does not provide medical advice, diagnosis, or treatment.
• Blood pressure readings taken at home may differ from clinical measurements.
• Always consult with a qualified healthcare professional for the interpretation of your blood pressure values.
• This app is not a substitute for regular medical check-ups.
• In case of very high or very low readings, seek medical attention immediately.
• The PDF export is designed as a convenience tool to share data with your doctor — it does not replace a proper medical assessment.

Normal blood pressure ranges and risk categories shown in this app are based on general medical guidelines and may not apply to every individual. Always follow the advice of your personal physician.'''
                    : '''Diese App wurde entwickelt, um Ihnen zu helfen, Ihre Blutdruckmessungen über die Zeit zu verfolgen und zu beobachten. Sie dient ausschließlich Informations- und Selbstbeobachtungszwecken.

Bitte beachten Sie:
• Diese App bietet keine medizinische Beratung, Diagnose oder Behandlung.
• Zu Hause gemessene Blutdruckwerte können von klinischen Messungen abweichen.
• Konsultieren Sie stets einen qualifizierten Arzt zur Interpretation Ihrer Blutdruckwerte.
• Diese App ersetzt keine regelmäßigen ärztlichen Kontrolluntersuchungen.
• Bei sehr hohen oder sehr niedrigen Werten suchen Sie sofort einen Arzt auf.
• Der PDF-Export ist als Hilfsmittel gedacht, um Daten mit Ihrem Arzt zu teilen – er ersetzt keine ärztliche Untersuchung.

Die in dieser App angezeigten Normalwerte und Risikokategorien basieren auf allgemeinen medizinischen Leitlinien und gelten möglicherweise nicht für jeden Einzelfall. Folgen Sie stets dem Rat Ihres persönlichen Arztes.''',
                style: TextStyle(fontSize: 15, height: 1.6, color: isDark ? Colors.grey.shade300 : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyPolicyPage extends StatelessWidget {
  const _PrivacyPolicyPage();

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0D47A1),
        title: Text(isEnglish ? 'Privacy Policy' : 'Datenschutzerklärung'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141C2E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.privacy_tip, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                isEnglish ? 'Privacy Policy' : 'Datenschutzerklärung',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LegalTexts.getPrivacyPolicy(isEnglish),
                style: TextStyle(fontSize: 15, height: 1.6, color: isDark ? Colors.grey.shade300 : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImprintPage extends StatelessWidget {
  const _ImprintPage();

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E1A) : const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0D47A1),
        title: Text(isEnglish ? 'Imprint' : 'Impressum'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141C2E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                isEnglish ? 'Imprint' : 'Impressum',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LegalTexts.getImprint(isEnglish),
                style: TextStyle(fontSize: 15, height: 1.6, color: isDark ? Colors.grey.shade300 : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
