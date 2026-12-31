# Prüfprotokoll

Je Release: was geprüft wurde, womit, Ergebnis und offene Punkte. Dazu die
Bewertung neuer Schwachstellen in Versionen, die im Einsatz sind.

## 1.1.1 (in Vorbereitung)

| Prüfung | Werkzeug | Ergebnis |
| --- | --- | --- |
| Bekannte Schwachstellen | cargo audit | offen: 3 Meldungen, siehe unten |
| Alter der Pakete (14 Tage) | `scripts/check-release-age.py` | in Ordnung, 481 Pakete |
| Geheimnisse | GitHub Secret Scanning | 0 Funde (31.12.2026) |
| Geheimnisse, ganze Historie | gitleaks (Workflow Security) | noch nicht gelaufen |
| Codeanalyse | CodeQL (Workflow Security) | noch nicht gelaufen |
| Tests, Clippy, Lizenzen | `scripts/check.sh` | in Ordnung: 113 Tests grün, Clippy für alle drei Systeme ohne Warnung, 408 Pakete mit erlaubter Lizenz |

Offen vor dem Release: `zbus` 5.19.2 und `zvariant` 5.15.2 übernehmen, sobald
sie 14 Tage alt sind (ab 12.01.2027).

## Bewertung vom 31.12.2026 für Version 1.1.0

Der monatliche Scan war am 25.12. fällig und wurde am 31.12. nachgeholt. Ab
1.1.1 läuft er jede Woche automatisch.

| Meldung | Paket | Erreichbar in MrSizeMe? | Maßnahme |
| --- | --- | --- | --- |
| RUSTSEC-2026-0592 | url | nein, in kein Programm eingebaut | mit 1.1.1 behoben |
| RUSTSEC-2026-0594 | cookie | nein, in kein Programm eingebaut | mit 1.1.1 behoben |
| RUSTSEC-2026-0649, -0650 | serde_json | nein, die Funktion `raw_value` ist nicht eingeschaltet | mit 1.1.1 behoben |
| RUSTSEC-2026-0659 | serde_json | nein, keine Tabellen mit Wahr/Falsch als Schlüssel | mit 1.1.1 behoben |
| RUSTSEC-2026-0724, -0740 | zbus | ja, nur Linux, mittel: ein anderes Programm desselben Benutzers kann die Verbindung zum Screenreader stören oder Speicher belegen | mit 1.1.1, sobald 14 Tage alt |
| RUSTSEC-2026-0741 | zvariant | wie zbus | mit 1.1.1, sobald 14 Tage alt |
| RUSTSEC-2026-0370, -0371, -0372 | zvariant, zbus_names | Hinweis: werden nicht mehr gepflegt. Sie kommen über die Fensterbibliothek herein | beobachten, beim Wechsel auf egui 0.38 prüfen |

Unter Windows und macOS ist keine der Schwachstellen erreichbar. Version 1.1.0
bleibt in der Verteilung.
