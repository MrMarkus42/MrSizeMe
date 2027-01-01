# Prüfprotokoll

Je Release: was geprüft wurde, womit, Ergebnis und offene Punkte. Dazu die
Bewertung neuer Schwachstellen in Versionen, die im Einsatz sind.

## 1.1.1 (in Vorbereitung)

| Prüfung | Werkzeug | Ergebnis |
| --- | --- | --- |
| Bekannte Schwachstellen | cargo audit | offen: 4 Meldungen, siehe unten (01.01.2027) |
| Alter der Pakete (14 Tage) | `scripts/check-release-age.py` | in Ordnung, 481 Pakete |
| Geheimnisse | GitHub Secret Scanning | 0 Funde (31.12.2026) |
| Geheimnisse, ganze Historie | gitleaks (Workflow Security) | 0 Funde (01.01.2027) |
| Codeanalyse | CodeQL für Rust, Python und Workflows (Workflow Security) | 0 Funde (01.01.2027) |
| Tests, Clippy, Lizenzen | `scripts/check.sh` | in Ordnung: 113 Tests grün, Clippy für alle drei Systeme ohne Warnung, 408 Pakete mit erlaubter Lizenz |

Offen vor dem Release: `zbus` 5.19.3 und `zvariant` 5.15.3 übernehmen, sobald
sie 14 Tage alt sind (ab 15.01.2027).

Erster Lauf auf GitHub am 01.01.2027: Clippy schlug auf allen drei Systemen
fehl, weil GitHub seit dem Vortag Rust 1.101 nutzt und dessen Clippy eine Zeile
in `src/history.rs` im Stil bemängelt. Die Zeile ist angepasst, das Ergebnis der
Rechnung bleibt gleich. Die Tests liefen dort deshalb noch nicht.

Vorschlag, noch nicht abgestimmt: die Rust-Version fest vorgeben, damit auch der
Compiler der 14-Tage-Regel folgt und neue Versionen den Bau nicht überraschend
anhalten.

## Bewertung vom 01.01.2027

| Meldung | Paket | Erreichbar in MrSizeMe? | Maßnahme |
| --- | --- | --- | --- |
| RUSTSEC-2026-0752 | zbus | nein: betrifft Dienste, die Objekte an- oder abmelden, während sie eine Anfrage beantworten. `accesskit_unix` 0.24.2 tut das nur aus seiner eigenen Ereignisschleife (im Quelltext geprüft) | mit 1.1.1, `zbus` 5.19.3 ist ab 15.01.2027 alt genug |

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
