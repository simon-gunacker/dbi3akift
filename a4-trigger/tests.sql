PRAGMA foreign_keys = ON;

-- Anna leiht Buch, erwartet bestand = 0 & system_log 'ausleihe'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2);

-- Ben will selbes buch, erwartet ERROR CHECK bestand >=0
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);

-- anna gibt Buch zurueck, erwartet bestand = 1, system_log 'rueckgabe'
UPDATE ausleihe SET status = 'beendet' WHERE id = 1;

-- ueberaellige ausleihen von ben werden auf gemahnt gesetzt
-- das kann zB von einem naechtlichen Skript realisiert werden
-- erwartet 2 mahnungen, bens guthaben von 5 auf -5, system_log 'mahnung'
INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum)
VALUES (2, 1, '2026-10-01', '2026-10-15'),
       (2, 1, '2026-10-01', '2026-10-15');
UPDATE ausleihe SET status = 'gemahnt'
WHERE status = 'aktiv' AND rueckgabedatum < DATE('now');

-- ben will wieder ausleihen, aber guthaben negativ, 
-- erwartet ERROR Nutzer is gesperrt
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 1);

-- mahnungen mit ungueltigen betraegen, erwartet ERROR Mahngebuehren muessen ...
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (2, 0);
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (2, -3);
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (2, NULL);

-- vereinfachte e-book ausleihe, erwartet korrekter eintrag in tabellen und keine ERROR
INSERT INTO v_ebook_ausleihe (nutzername, titel, dauer_tage)
VALUES ('Anna Muster', 'Digitale Welten', 7);

-- nicht existented e-book leihen, erwartet ERROR e-book nicht gefunden
INSERT INTO v_ebook_ausleihe (nutzername, titel, dauer_tage)
VALUES ('Anna Muster', 'Gibt es nicht', 7);

-- ben wird geloescht, erwartet bens ausleihen und mahnungen geloescht, system_log 'nutzer_geloescht'
DELETE FROM nutzer WHERE id = 2;

-- medium loeschen, erwartet system_log 'medium_geloescht'
-- ausgeleihte medien koennen wegen foreign key nicht geloescht werden!
INSERT INTO medium (titel, typ, bestand) VALUES ('Testbuch', 'buch', 1);
DELETE FROM medium WHERE titel = 'Testbuch';