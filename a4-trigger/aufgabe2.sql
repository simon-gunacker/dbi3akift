-- Augabenstellung
/*
Wird eine Ausleihe überfällig, soll automatisch eine Mahnung im System erfasst werden. 
Gleichzeitig soll dem betroffenen Nutzer der entsprechende Betrag sofort vom Guthaben abgezogen werden. 
Wird das Guthaben dadurch negativ, darf der Nutzer vorerst keine neuen Ausleihen mehr tätigen.
*/

-- zusätzliche Notizen 
/*
Es gibt eine tägliche Mahngebühr von 20 Cent (Wie bei der Bibliothek der TU Graz)
Mahngebühren für ein Buch betragem maximal 15 €
*/

--triggers

CREATE TRIGGER IF NOT EXISTS neue_mahnung
AFTER UPDATE ON ausleihe
FOR EACH ROW
WHEN NEW.status = 'gemahnt' AND OLD.status != 'gemahnt'
BEGIN 

INSERT INTO mahnung (ausleihe_id, betrag) VALUES (NEW.id, 0.2);

END;


CREATE TRIGGER IF NOT EXISTS ausleihung_ueberschritten
AFTER INSERT ON system_log
FOR EACH ROW
WHEN NEW.aktion = 'taegliche kontrolle'
BEGIN

UPDATE mahnung
SET betrag = ROUND ((betrag + 0.2), 2) 
WHERE ausleihe_id IN (
    SELECT id FROM ausleihe
    WHERE (status = 'gemahnt' OR status = 'gesperrt')
    AND betrag < 15
);

UPDATE ausleihe
SET status = 'gemahnt'
WHERE DATE('now') > rueckgabedatum AND status = 'aktiv';

UPDATE nutzer
SET konto_guthaben = ROUND(konto_guthaben - (0.2 * (
    SELECT COUNT(*) FROM ausleihe 
    WHERE (status = 'gemahnt' OR status = 'gesperrt') AND nutzer_id = nutzer.id AND id IN (
        SELECT ausleihe_id FROM mahnung
        WHERE betrag < 15
        ))), 2)
WHERE id IN (
    SELECT nutzer_id FROM ausleihe
    WHERE status = 'gemahnt' OR status = 'gesperrt'
);

END;


CREATE TRIGGER IF NOT EXISTS mahnung_zu_sperrung
BEFORE UPDATE ON nutzer
FOR EACH ROW
WHEN NEW.konto_guthaben < 0
BEGIN

UPDATE ausleihe
SET status = 'gesperrt'
WHERE nutzer_id = NEW.id;

END;


CREATE TRIGGER IF NOT EXISTS gesperrter_user_ausleihe
BEFORE INSERT ON ausleihe
FOR EACH ROW
WHEN NEW.nutzer_id IN (SELECT nutzer_id FROM  ausleihe WHERE status = 'gesperrt')
BEGIN

SELECT RAISE(ABORT, 'Nutzer ist gesperrt aufgrund eines niedrigen Guthaben');

END;




--test
INSERT INTO nutzer (name, konto_guthaben) VALUES ('Max Mustermann', 1.00);

INSERT INTO ausleihe (id, nutzer_id, medium_id, rueckgabedatum) VALUES (12, 2, 3, '2026-11-12');
INSERT INTO ausleihe (id, nutzer_id, medium_id, rueckgabedatum) VALUES (13, 3, 3, '2026-11-12');
INSERT INTO ausleihe (id, nutzer_id, medium_id, rueckgabedatum) VALUES (14, 3, 3, '2026-11-12');
INSERT INTO ausleihe (id, nutzer_id, medium_id, rueckgabedatum) VALUES (15, 3, 3, '2026-11-12');
INSERT INTO ausleihe (id, nutzer_id, medium_id, rueckgabedatum) VALUES (16, 1, 3, '2026-11-12');


SELECT * FROM ausleihe
WHERE id = 12;
/*
│ id │ nutzer_id │ medium_id │ startdatum │ rueckgabedatum │ status │
╞════╪═══════════╪═══════════╪════════════╪════════════════╪════════╡
│ 12 │         2 │         3 │ 2026-11-28 │ 2026-11-12     │ aktiv  │
*/

SELECT * FROM mahnung;
/*

*/

INSERT INTO system_log (aktion) VALUES ('taegliche kontrolle');

SELECT * FROM ausleihe
WHERE id > 11 AND id < 18;
/*
│ id │ nutzer_id │ medium_id │ startdatum │ rueckgabedatum │ status  │
╞════╪═══════════╪═══════════╪════════════╪════════════════╪═════════╡
│ 12 │         2 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt │
│ 13 │         3 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt │
│ 14 │         3 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt │
│ 15 │         3 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt │
│ 16 │         1 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt │
*/

SELECT * FROM mahnung 
WHERE ausleihe_id > 11 AND ausleihe_id < 18;
/*
│ id │ ausleihe_id │ betrag │   datum    │
╞════╪═════════════╪════════╪════════════╡
│  1 │          12 │    0.2 │ 2026-11-28 │
│  2 │          13 │    0.2 │ 2026-11-28 │
│  3 │          14 │    0.2 │ 2026-11-28 │
│  4 │          15 │    0.2 │ 2026-11-28 │
│  5 │          16 │    0.2 │ 2026-11-28 │
*/

SELECT * FROM nutzer;
/*
│ id │      name      │ konto_guthaben │
╞════╪════════════════╪════════════════╡
│  1 │ Anna Muster    │            9.8 │
│  2 │ Ben Beispiel   │            4.8 │
│  3 │ Max Mustermann │            0.4 │
*/


INSERT INTO ausleihe (id, nutzer_id, medium_id, rueckgabedatum) VALUES (17, 1, 3, '2026-11-12');
INSERT INTO system_log (aktion) VALUES ('taegliche kontrolle');


SELECT * FROM ausleihe
WHERE id > 11 AND id < 18;
/*
│ id │ nutzer_id │ medium_id │ startdatum │ rueckgabedatum │  status  │
╞════╪═══════════╪═══════════╪════════════╪════════════════╪══════════╡
│ 12 │         2 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt  │
│ 13 │         3 │         3 │ 2026-11-28 │ 2026-11-12     │ gesperrt │
│ 14 │         3 │         3 │ 2026-11-28 │ 2026-11-12     │ gesperrt │
│ 15 │         3 │         3 │ 2026-11-28 │ 2026-11-12     │ gesperrt │
│ 16 │         1 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt  │
│ 17 │         1 │         3 │ 2026-11-28 │ 2026-11-12     │ gemahnt  │
*/

SELECT * FROM mahnung 
WHERE ausleihe_id > 11 AND ausleihe_id < 18;
/*
│ id │ ausleihe_id │ betrag │   datum    │
╞════╪═════════════╪════════╪════════════╡
│  1 │          12 │    0.4 │ 2026-11-28 │
│  2 │          13 │    0.4 │ 2026-11-28 │
│  3 │          14 │    0.4 │ 2026-11-28 │
│  4 │          15 │    0.4 │ 2026-11-28 │
│  5 │          16 │    0.4 │ 2026-11-28 │
│  6 │          17 │    0.2 │ 2026-11-28 │
*/

SELECT * FROM nutzer;
/*
│ id │      name      │ konto_guthaben │
╞════╪════════════════╪════════════════╡
│  1 │ Anna Muster    │            9.4 │
│  2 │ Ben Beispiel   │            4.6 │
│  3 │ Max Mustermann │           -0.2 │
*/

INSERT INTO ausleihe (nutzer_id, medium_id, rueckgabedatum) VALUES (3, 3, '2026-11-12');
/*
Error near line [nummer]: Nutzer ist gesperrt aufgrund eines niedrigen Guthaben
*/


UPDATE mahnung 
SET betrag = 15
WHERE ausleihe_id = 15;


INSERT INTO system_log (aktion) VALUES ('taegliche kontrolle');

SELECT * FROM mahnung
WHERE ausleihe_id = 15;
/*
│ id │ ausleihe_id │ betrag │   datum    │
╞════╪═════════════╪════════╪════════════╡
│  4 │          15 │     15 │ 2026-11-28 │
*/

SELECT * FROM nutzer 
WHERE id = 3;
/*
│ id │      name      │ konto_guthaben │
╞════╪════════════════╪════════════════╡
│  3 │ Max Mustermann │           -0.6 │
*/
