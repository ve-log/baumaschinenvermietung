# VE-Log Baumaschinenvermietung – Firebase-Startpaket mit SQL-Migrationsplan

## Was dieses Paket enthält

- `index.html`: die von dir hochgeladene VE-Log-Weboberfläche
- `firestore.rules`: Firestore-Sicherheitsregeln passend zur aktuellen App
- `README.md`: vollständige Einrichtungsanleitung
- `SECURITY_AND_LIMITATIONS.md`: wichtige Sicherheits- und Funktionsgrenzen des aktuellen Standes
- `sql/01_VELog_schema.sql`: SQL-Server-Zielstruktur für die spätere Migration
- `docs/FIREBASE_TO_SQL_MIGRATION.md`: Datenzuordnung und geplanter Umstellungsablauf

**Wichtig:** Das ist ein vollständiges Start-/Einrichtungspaket für den vorhandenen Firebase-Prototyp und die geplante SQL-Zielstruktur. Es ist noch keine produktionsfertige Vermietsoftware. Insbesondere sind Offline-Synchronisierung, vollständige Rollen-/Rechteverwaltung, serverseitige API und die automatische Firebase-zu-SQL-Migration noch nicht implementiert.

## 1. Firebase-Projekt vorbereiten

1. Öffne https://console.firebase.google.com/ und erstelle ein Projekt für VE-Log.
2. Füge eine Web-App hinzu und kopiere die Firebase-Webkonfiguration.
3. Öffne `index.html` und suche nach `var FIREBASE_CONFIG = { ... }`.
4. Ersetze dort die vorhandenen Projektwerte durch die Werte deines eigenen Firebase-Projekts.
5. Firebase Authentication öffnen:
   - E-Mail/Passwort aktivieren
   - Anonyme Anmeldung aktivieren (für die Gastansicht)
6. Firestore Database erstellen:
   - Produktionsmodus
   - Standort möglichst passend zum Unternehmen in Europa (Standort nach Projektanlage nicht ohne Weiteres änderbar)
7. In Firestore → Regeln den kompletten Inhalt aus `firestore.rules` einsetzen und veröffentlichen.
8. Erst danach die Ersteinrichtung ausführen.

## 2. Erstadministrator anlegen

1. Die Webseite zunächst nur über eine kontrollierte Testadresse öffnen.
2. `Erste Einrichtung` wählen.
3. Vollständigen Namen und eine individuelle Sicherheitsnummer eintragen.
4. Prüfen, ob der Administrator angelegt wurde.
5. Direkt danach die Ersteinrichtung als abgeschlossen betrachten und keine weiteren Ersteinrichtungsversuche zulassen.

Die Regeln erlauben den ersten Admin nur, solange `config/setup` noch nicht existiert. Trotzdem sollte die Erstinstallation nicht lange öffentlich erreichbar sein.

## 3. Mitarbeiter anlegen

- Der Administrator legt Mitarbeiter in der Mitarbeiterverwaltung an.
- Jeder Mitarbeiter erhält ein eigenes Firebase-Authentication-Konto.
- Der Mitarbeiterdatensatz in `staff` enthält Name, Rolle und Aktivstatus.
- Bei Ausscheiden oder Verlust eines Geräts: Konto deaktivieren und zusätzlich in Firebase Authentication prüfen/sperren.
- Ein Mitarbeiterkonto nicht nur aus `staff` entfernen: Das Firebase-Auth-Konto muss separat deaktiviert/gelöscht werden.

**Sicherheitsnummern:** Die vorhandene Oberfläche verwendet 6–12 Ziffern als Firebase-Passwort. Das ist für ein produktives Unternehmenssystem zu schwach. Vor echtem Betrieb sollte auf individuelle starke Passwörter oder einen geeigneten zentralen Login umgestellt werden. PINs niemals in Firestore speichern.

## 4. Test vor Nutzung

Mit mindestens zwei Testkonten prüfen:

- Administrator kann Maschinen und Mitarbeiter verwalten.
- Aktiver Mitarbeiter kann Maschinen, Protokolle und Dokumente lesen/schreiben.
- Deaktivierter Mitarbeiter erhält keinen Zugriff.
- Anonymer Gast kann nur die ausdrücklich für Gäste bereitgestellten Daten sehen.
- Gast kann keine Maschinen-Stammdaten, Werkstatt-Einträge oder Mitarbeiterdaten lesen.
- Nicht angemeldete Nutzer können keine geschützten Daten lesen oder ändern.
- Ein Mitarbeiter kann keine Administratorrechte selbst vergeben.

Die aktuelle App-/Regel-Kombination hat bekannte Grenzen. Vor produktivem Einsatz unbedingt `SECURITY_AND_LIMITATIONS.md` lesen.

## 5. Hosting

Die README der ursprünglichen App beschreibt GitHub Pages. Für betriebliche Daten empfehlen wir jedoch eine kontrollierte Veröffentlichung mit HTTPS, begrenzten autorisierten Domains und einer Prüfung der Datenschutz-/Hosting-Anforderungen. GitHub Pages ist öffentlich erreichbar; die Firestore-Regeln müssen deshalb sämtliche Datenzugriffe absichern.

Firebase-Webkonfiguration im Browser ist grundsätzlich sichtbar. Der API-Key ist kein Datenbankpasswort. Beschränke ihn in der Google-Cloud-Konsole auf die benötigten APIs und Domains und aktiviere geeignete Schutzmaßnahmen wie App Check, sobald die App dafür vorbereitet ist.

## 6. Dateien, Fotos und Unterschriften

Der aktuelle Code speichert Bilder und Dokumente als Data-URL direkt in Firestore (`files`). Die App begrenzt Uploads auf 650 KB. Das ist nur eine Übergangslösung:
- Firestore ist keine Dokumentenablage.
- Data-URLs vergrößern Dateien.
- Firestore-Dokumente haben eine Größenbegrenzung.
- Unterschriften und Schadensbilder sind betriebliche Nachweise und brauchen ein klares Berechtigungs- und Aufbewahrungskonzept.

Für den produktiven Ausbau sollte Firebase Storage oder später ein geschützter Dateispeicher auf dem eigenen Server genutzt werden. Die Datenbank speichert dann nur Datei-ID, Pfad, Typ, Größe, Prüfsumme und Metadaten.

## 7. Spätere SQL-Umstellung

Die SQL-Zielstruktur liegt unter `sql/01_VELog_schema.sql`. Sie ist ein Ausgangspunkt und wird noch nicht von der aktuellen Webseite verwendet.

Geplanter Ablauf:
1. SQL Server-Version/Edition und DocuWare-Instanz prüfen.
2. Freigabe durch DocuWare-/SQL-Administrator einholen.
3. Separate Datenbank `VELog` und separaten SQL-Login anlegen.
4. Node.js-Backend mit API für Maschinen, Vermietungen, Protokolle, Dokumente und Mitarbeiter entwickeln.
5. Firebase-Daten exportieren und in die SQL-Zielstruktur transformieren.
6. Anzahl, Stichproben, Fotos, Zeitstempel und Referenzen prüfen.
7. Schreibzugriffe kontrolliert umstellen.
8. Firebase erst abschalten, wenn SQL produktiv geprüft und gesichert ist.

Nicht direkt vom Browser aus mit SQL Server verbinden. SQL-Zugangsdaten gehören ausschließlich auf den Server ins Backend.

## 8. Datenschutz und Betrieb

Vor produktivem Einsatz klären:
- Verantwortlichkeit und Rechtsgrundlage für Kundendaten, Fotos und Unterschriften
- Informationspflichten gegenüber Mietern und Mitarbeitern
- Lösch- und Aufbewahrungsfristen
- Zugriffsschutz und Rollen
- Protokollierung administrativer Änderungen
- Backup, Wiederherstellung und regelmäßige Restore-Tests
- Auftragsverarbeitung und Hostingstandort
- HTTPS und Geräte-/Kontoschutz

Dieses Paket ersetzt keine Datenschutz-, IT-Sicherheits- oder Rechtsprüfung.
