# Changelog

## 1.2.1 — 2027-01-01

- Blockiert eine Firewall, ein Sicherheits-Plugin oder ein Passwortschutz die Lizenzabfrage, bleiben freigeschaltete Funktionen wie bei einem Serverausfall bis zu 7 Tage aktiv. Bisher gingen sie sofort aus.
- Nur eine Absage des Lizenzservers selbst (Fehlercode `mlab_ls_…`) sperrt, zum Beispiel bei ungültigem Schlüssel oder erreichtem Website-Limit.
- Die Meldung nach dem Speichern sagt nicht mehr «aktiv», denn die Lizenz kann abgelaufen sein oder das Plugin nicht enthalten. Das zeigt die Statuszeile.

## 1.2.0 — 2027-01-01

- Meldet der Lizenzserver eine neue Plugin-Version, erscheint sie nach wenigen Minuten auch in der normalen Update-Liste von WordPress. Bisher dauerte das bis zu 12 Stunden.
- Die Suche läuft im Hintergrund (WP-Cron) und nur für Plugins, deren Version sich geändert hat.

## 1.1.0 — 2026-11-10

- Neue REST-Route `POST mlab-license/v1/refresh`: löst eine sofortige Lizenzprüfung aus, damit Änderungen auf dem Server ohne Wartezeit ankommen.
- Die Route ist öffentlich, löst aber höchstens eine Prüfung pro Minute aus (Option `mlab_license_ping_at`) und tut ohne Schlüssel nichts.
- Die Antwort ist immer nur `{ "ok": true }`: kein Zustand, keine Produkte, kein Schlüssel. Es wird nichts freigeschaltet, ausser der Server bestätigt es bei der Prüfung.

## 1.0.0 — 2026-11-10

- Erste Version: ein Lizenzschlüssel pro Website für alle MomentumLab-Plugins, mit und ohne MomentumLab Core.
- Freischaltungen ohne Anfrage im Frontend, 7 Tage Kulanz bei Serverausfall.
- Übernimmt Schlüssel aus MomentumLab Core und MomentumLab SEO.
