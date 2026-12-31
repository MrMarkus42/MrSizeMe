# Projektangaben MrSizeMe

* **Zweck:** zeigt, welche Ordner und Dateien den Platz auf den Platten belegen, und hilft beim Aufräumen.
* **Basisprojekt:** keines, Eigenentwicklung in Rust.
* **Verteilung:** öffentlich über GitHub Releases, signiert mit minisign. Ablauf: `docs/RELEASE.md`.
* **Bauen und prüfen:** nur auf dem Linux-Rechner und über GitHub Actions, nie auf dem Windows-PC.

## Wo was steht

| Pflichtangabe | Datei |
| --- | --- |
| Zweck, Bauen, Nutzen | `README.md` |
| Änderungen | `CHANGELOG.md` |
| Entscheidungen, offene Punkte, Ideen | `docs/KONZEPT.md` |
| Sicherheit, Probleme melden | `SECURITY.md` |
| Prüfprotokoll je Release | `docs/PRUEFPROTOKOLL.md` |

## Prüfungen

* `scripts/check.sh`: alle Prüfungen vor einem Release (Freigabe-Tor).
* `scripts/update-deps.sh`: Pakete auf den neuesten Stand bringen, der mindestens 14 Tage alt ist.
* Workflow `Security`: Schwachstellen, Geheimnisse und Codeanalyse bei jedem Push und jede Woche.

## Abweichungen

* Texte für Nutzer im Repo (README, SECURITY, CHANGELOG) sind auf Englisch, weil das Projekt öffentlich ist. Interne Unterlagen sind auf Deutsch.
