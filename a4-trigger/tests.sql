.headers ON
.mode box
.read schema.sql
.read testdaten.sql
.read triggers.sql

---------------------------
-- 1. Bestandsverwaltung --
---------------------------

.print '--- 1.1 Normale Ausleihe - Bestand "Der Zauberberg" -1 ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 1);
SELECT id, titel, bestand FROM medium WHERE id = 1;

.print '--- 1.2 Letztes Exemplar ausleihen "Programmieren lernen mit Python" -1 ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2);
SELECT id, titel, bestand FROM medium WHERE id = 2;

.print '--- 1.3 Ausleihe bei Bestand 0, es sollte Fehler kommen weil nichts mehr möglich ist ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2,2);
SELECT COUNT(*) AS anzahl_ausleihen FROM ausleihe;

.print '--- 1.4 Rückgabe vom Python Buch ---'
UPDATE ausleihe SET status = 'beendet' WHERE id = 2;
SELECT id, titel, bestand FROM medium WHERE id = 2;

---------------------------------------------------
-- 2. Überfällige Ausleihen und Mahngebühren     --
--    Mahngebühr fix 10.00 Euro             --
---------------------------------------------------

.print '--- 2.1 Annas Ausleihe (id 1) wird überfällig - Mahnung 10€ : Anna 0€ ---'
UPDATE ausleihe SET status = 'gemahnt' WHERE id = 1;
SELECT * FROM mahnung;
SELECT id, name, konto_guthaben FROM nutzer;

.print '--- 2.2 Anna nochmal mahnen - sollte keine 2. Mahnung gehen ---'
UPDATE ausleihe SET status = 'gemahnt' WHERE id = 1;
SELECT COUNT(*) AS anzahl_mahnungen FROM mahnung;
SELECT id, name, konto_guthaben FROM nutzer WHERE id = 1;

.print '--- 2.3 Ben leiht "Digitale Welten" aus und gibt es normal zurück - sollte keine mahnung bekommen ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 3);
UPDATE ausleihe SET status = 'beendet' WHERE id = 3;
SELECT COUNT(*) AS anzahl_mahnungen FROM mahnung;
SELECT id, name, konto_guthaben FROM nutzer WHERE id = 2;

.print '--- 2.4 Ben leiht "Der Zauberberg" aus, Rückgabefrist aber schon abgelaufen - Mahnung! ---'
INSERT INTO ausleihe (nutzer_id, medium_id, startdatum, rueckgabedatum)
VALUES (2, 1, DATE('now', '-30 day'), DATE('now', '-16 day'));
UPDATE ausleihe SET status = 'gemahnt' WHERE id = 4;
SELECT * FROM mahnung;
SELECT id, name, konto_guthaben FROM nutzer WHERE id = 2;

.print '--- 2.5 Ben (-5€), will "Digitale Welten" ausleihen, gesperrt, Fehler! ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 3);
SELECT COUNT(*) AS anzahl_ausleihen FROM ausleihe;

.print '--- 2.6 Anna (0€), leiht "Digitale Welten" aus - erlaubt ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 3);
SELECT COUNT(*) AS anzahl_ausleihen FROM ausleihe;

--------------------------------------
-- 3. Vereinfachte Ausleihe e-Books --
--------------------------------------

.print '--- 3.1 Anna leiht E-Book "Digitale Welten" für 7 Tage aus ---'
INSERT INTO view_ebook_ausleihe (nutzername, titel, dauer) VALUES ('Anna Muster', 'Digitale Welten', 7);
SELECT * FROM ausleihe ORDER BY id;
SELECT * FROM view_ebook_ausleihe;

.print '--- 3.2 Ann will Buch "Der Zauberberg" als E-Book ausleihen - Fehler! ---'
INSERT INTO view_ebook_ausleihe (nutzername,titel, dauer) VALUES ('Anna Muster', 'Der Zauberberg', 7);
SELECT * FROM ausleihe ORDER BY id;
SELECT * FROM view_ebook_ausleihe;

.print '--- 3.3 Unbekannter Nutzer will E-Book ausborgen - Fehler! ---'
INSERT INTO view_ebook_ausleihe (nutzername, titel, dauer) VALUES ('Asmir Boesewicht', 'Digitale Welten', 7);
SELECT * FROM ausleihe ORDER BY id;

.print '--- 3.4 Ben (-5 €, gesperrt) will E-Book ausleihen - Fehler! ---'
INSERT INTO view_ebook_ausleihe (nutzername, titel, dauer) VALUES ('Ben Beispiel', 'Digitale Welten', 7);
SELECT * FROM ausleihe ORDER BY id;

-------------------------------------
-- 4. Automatische Aufräumarbeiten --
-------------------------------------

.print '--- 4.1 Ben löschen ---'
DELETE FROM nutzer WHERE id = 2;
SELECT * FROM nutzer;
SELECT COUNT(*) AS bens_ausleihen FROM ausleihe WHERE nutzer_id = 2;
SELECT * FROM mahnung;
SELECT id, titel, bestand FROM medium;
SELECT * FROM system_log WHERE aktion = 'nutzer_geloescht';

.print '--- 4.2 Anna löschen ---'
DELETE FROM nutzer WHERE id = 1;
SELECT COUNT(*) AS annas_ausleihen FROM ausleihe WHERE nutzer_id = 1;
SELECT COUNT(*) AS anzahl_mahnungen FROM mahnung;
SELECT id, titel, bestand FROM medium;
SELECT * FROM system_log WHERE aktion = 'nutzer_geloescht';

.print '--- 4.3 Nicht vorhandenen Nutzer löschen - nichts passiert, kein Eintrag im Log ---'
DELETE FROM nutzer WHERE id = 67;
SELECT COUNT(*) AS anzahl_log_eintraege FROM system_log WHERE aktion = 'nutzer_geloescht';

---------------------------------------
-- 5. Nachvollziehbarkeit Änderungen --
---------------------------------------

-- Neue Testnutzerin anlegen, weil schon alle gelöscht wurden
INSERT INTO nutzer (name, konto_guthaben) VALUES ('Sonia Lauser', 20.00);

.print '--- 5.1 Sonia leiht "Programmieren lernen mit Python" aus - Log ausleihe ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (3, 2);
SELECT * FROM system_log ORDER BY id DESC LIMIT 1;

.print '--- 5.2 Sonia gibt das Buch wieder zurück - Log rueckgabe ---'
UPDATE ausleihe SET status = 'beendet' WHERE id = 7;
SELECT * FROM system_log ORDER BY id DESC LIMIT 1;

.print '--- 5.3 Sonia leiht Zauberberg aus und wird gemahnt - Log ausleihe und mahnung ---'
INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (3, 1);
UPDATE ausleihe SET status = 'gemahnt' WHERE id = 8;
SELECT * FROM system_log ORDER BY id DESC LIMIT 3;

.print '--- 5.4 Neues Medium anlegen und löschen - Log medium_geloescht ---'
INSERT INTO medium (titel, typ, bestand) VALUES ('Fourth Wing', 'buch', 1);
DELETE FROM medium WHERE titel = 'Fourth Wing';
SELECT * FROM system_log ORDER BY id DESC LIMIT 1;

.print '--- 5.5 Medium mit Ausleihe löschen (zauberberg) - Fehler, kein Log-Eintrag ---'
DELETE FROM medium WHERE id = 1;
SELECT COUNT(*) AS anzahl_medium_geloescht FROM system_log WHERE aktion = 'medium_geloescht';

.print '--- 5.6 Auswertung v Anzahl der Einträge pro Aktion ---'
SELECT aktion, COUNT(*) AS anzahl FROM system_log GROUP BY aktion ORDER BY aktion;

------------------------------
-- 6. Plausibilitätsprüfung --
------------------------------

.print '--- 6.1 Mahnung mit 0 EUR - Fehler! ---'
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (8, 0);
SELECT COUNT(*) AS anzahl_mahnungen FROM mahnung;

.print '--- 6.2 Mahnung mit -5 EUR - Fehler! ---'
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (8, -5);
SELECT COUNT(*) AS anzahl_mahnungen FROM mahnung;

.print '--- 6.3 Mahnung mit 10 EUR - erlaubt ---'
INSERT INTO mahnung (ausleihe_id, betrag) VALUES (8, 10);
SELECT * FROM mahnung;

.print '--- 6.4 Betrag v bestehender Mahnung wird auf 0EUR geändert - Fehler! ---'
UPDATE mahnung SET betrag = 0 WHERE id = 3;
SELECT * FROM mahnung WHERE id = 3;

.print '--- 6.5 Kein Log-Eintrag für abgelehnte Mahnungen ---'
SELECT * FROM system_log WHERE aktion = 'mahnung';