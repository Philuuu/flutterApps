import 'package:flutter/services.dart';

class ContactInfo {
  static String name = 'Philipp Neuberger';
  static String street = 'Breisgaustr. 17';
  static String city = '76297 Stutensee';
  static String countryEn = 'Germany';
  static String countryDe = 'Deutschland';
  static String email = 'dev@neuberger.cloud';

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      final content = await rootBundle.loadString('app.properties');
      for (final line in content.split('\n')) {
        if (line.trim().isEmpty || line.startsWith('#')) continue;
        final parts = line.split('=');
        if (parts.length != 2) continue;
        final key = parts[0].trim();
        final value = parts[1].trim();
        switch (key) {
          case 'contact.name':
            name = value;
          case 'contact.street':
            street = value;
          case 'contact.city':
            city = value;
          case 'contact.country.en':
            countryEn = value;
          case 'contact.country.de':
            countryDe = value;
          case 'contact.email':
            email = value;
        }
      }
      _loaded = true;
    } catch (_) {
      _loaded = true;
    }
  }
}

class LegalTexts {
  // ==========================================================================
  // PRIVACY POLICY
  // ==========================================================================

  static const String _privacyPolicyEn = '''Last updated: June 2025

1. Data Collection
Blood Pressure stores all your data locally on your device. We do not collect, transmit, or store any personal information on external servers.

2. Local Storage
• Blood pressure measurements and tracking data are stored only on your device
• No account creation is required
• No personal information is collected

3. Third-Party Services
This app does not use any third-party analytics, advertising, or tracking services.

4. Data Security
Your data is stored using your device's secure storage mechanisms. We recommend keeping your device's operating system updated for optimal security.

5. Data Deletion
You can delete all your data at any time through the app's settings. Uninstalling the app will also remove all stored data.

6. Children's Privacy
This app does not knowingly collect information from children under 13.

7. Changes to This Policy
We may update this privacy policy from time to time. Any changes will be reflected in the app.

8. Contact
For questions about this privacy policy, please contact us through the app store listing.''';

  static const String _privacyPolicyDe = '''Zuletzt aktualisiert: Juni 2025

1. Datenerfassung
Blutdruck speichert alle Ihre Daten lokal auf Ihrem Gerät. Wir erfassen, übertragen oder speichern keine persönlichen Informationen auf externen Servern.

2. Lokale Speicherung
• Blutdruckmessungen und Tracking-Daten werden nur auf Ihrem Gerät gespeichert
• Keine Kontoerstellung erforderlich
• Keine persönlichen Informationen werden erfasst

3. Drittanbieterdienste
Diese App verwendet keine Analyse-, Werbe- oder Tracking-Dienste von Drittanbietern.

4. Datensicherheit
Ihre Daten werden mit den sicheren Speichermechanismen Ihres Geräts gespeichert. Wir empfehlen, das Betriebssystem Ihres Geräts für optimale Sicherheit aktuell zu halten.

5. Datenlöschung
Sie können alle Ihre Daten jederzeit über die Einstellungen der App löschen. Die Deinstallation der App entfernt ebenfalls alle gespeicherten Daten.

6. Datenschutz für Kinder
Diese App erfasst wissentlich keine Informationen von Kindern unter 13 Jahren.

7. Änderungen dieser Richtlinie
Wir können diese Datenschutzrichtlinie von Zeit zu Zeit aktualisieren. Alle Änderungen werden in der App widergespiegelt.

8. Kontakt
Bei Fragen zu dieser Datenschutzrichtlinie kontaktieren Sie uns bitte über den App-Store-Eintrag.''';

  // ==========================================================================
  // IMPRINT
  // ==========================================================================

  static const String _imprintEnTemplate = '''Information according to § 5 TMG

Blood Pressure
{name}
{street}
{city}
{country}

Contact:
Email: {email}

Responsible for content according to § 55 Abs. 2 RStV:
{name}
{street}
{city}

Disclaimer:
Despite careful content control, we assume no liability for the content of external links. The operators of the linked pages are solely responsible for their content.

Copyright:
The content and works created by the site operators on these pages are subject to German copyright law. Duplication, processing, distribution, or any form of commercialization of such material beyond the scope of the copyright law shall require the prior written consent of its respective author or creator.''';

  static const String _imprintDeTemplate = '''Angaben gemäß § 5 TMG

Blutdruck
{name}
{street}
{city}
{country}

Kontakt:
E-Mail: {email}

Verantwortlich für den Inhalt nach § 55 Abs. 2 RStV:
{name}
{street}
{city}

Haftungsausschluss:
Trotz sorgfältiger inhaltlicher Kontrolle übernehmen wir keine Haftung für die Inhalte externer Links. Für den Inhalt der verlinkten Seiten sind ausschließlich deren Betreiber verantwortlich.

Urheberrecht:
Die durch die Seitenbetreiber erstellten Inhalte und Werke auf diesen Seiten unterliegen dem deutschen Urheberrecht. Die Vervielfältigung, Bearbeitung, Verbreitung und jede Art der Verwertung außerhalb der Grenzen des Urheberrechtes bedürfen der schriftlichen Zustimmung des jeweiligen Autors bzw. Erstellers.''';

  static String getPrivacyPolicy(bool isEnglish) =>
      isEnglish ? _privacyPolicyEn : _privacyPolicyDe;

  static String getImprint(bool isEnglish) {
    final template = isEnglish ? _imprintEnTemplate : _imprintDeTemplate;
    final country = isEnglish ? ContactInfo.countryEn : ContactInfo.countryDe;
    return template
        .replaceAll('{name}', ContactInfo.name)
        .replaceAll('{street}', ContactInfo.street)
        .replaceAll('{city}', ContactInfo.city)
        .replaceAll('{country}', country)
        .replaceAll('{email}', ContactInfo.email);
  }
}
