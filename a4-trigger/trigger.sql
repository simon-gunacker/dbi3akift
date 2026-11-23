/* Aufgabe 1 */

DROP TRIGGER IF EXISTS check_bestand;
CREATE TRIGGER check_bestand
BEFORE INSERT ON ausleihe
BEGIN
    SELECT CASE
    WHEN (SELECT bestand FROM medium WHERE id = NEW.medium_id) <= 0 THEN
    RAISE(ABORT, 'bestand leer')

    WHEN (SELECT konto_guthaben FROM nutzer WHERE id = NEW.nutzer_id) < 0 THEN RAISE (ABORT, 'Nutzer gesperrt')

    END;
END;

DROP TRIGGER IF EXISTS update_bestand;
CREATE TRIGGER update_bestand
AFTER INSERT ON ausleihe
BEGIN
UPDATE medium SET bestand = bestand - 1 WHERE id = NEW.medium_id;
END;


/* Aufgabe 2 */

DROP TRIGGER IF EXISTS mahnung;
CREATE TRIGGER mahnung
AFTER UPDATE OF status ON ausleihe
WHEN OLD.status = 'aktiv' AND NEW.status = 'gemahnt'
BEGIN
    INSERT INTO mahnung(ausleihe_id, betrag) VALUES (NEW.id, 2.00);
    UPDATE nutzer SET konto_guthaben = konto_guthaben - 2.00 WHERE id = NEW.nutzer_id;
END;

DROP TRIGGER IF EXISTS rueckgabe;
CREATE TRIGGER rueckgabe
AFTER UPDATE OF status ON ausleihe
WHEN OLD.status != 'beendet' AND NEW.Status = 'beendet'
BEGIN
    UPDATE medium SET bestand = bestand + 1 WHERE id = NEW.medium_id;
END;

/* Aufgabe 3 */

CREATE TABLE IF NOT EXISTS ebook_formular (
    nutzername TEXT NOT NULL,
    titel TEXT NOT NULL,
    dauer INTEGER NOT NULL CHECK (dauer > 0)
);

DROP TRIGGER IF EXISTS ebook_ausleihe;
CREATE TRIGGER ebook_ausleihe
AFTER INSERT ON ebook_formular
BEGIN
    SELECT CASE
        WHEN NOT EXISTS (SELECT 1 FROM medium WHERE titel = NEW.titel AND typ = 'ebook')
        THEN RAISE(ABORT, 'Kein E-Book mit diesem Titel vorhanden.')
END;

    INSERT INTO ausleihe (nutzer_id, medium_id, rueckgabedatum)
    VALUES (
        (SELECT id FROM nutzer WHERE name = NEW.nutzername),
        (SELECT id FROM medium WHERE titel = NEW.titel AND typ = 'ebook'),
        DATE('now', NEW.dauer)
        );
END;


/* Aufgabe 4 */

DROP TRIGGER IF EXISTS delete_data
CREATE TRIGGER delete_data
BEFORE DELETE ON nutzer
BEGIN
    DELETE FROM mahnung
    WHERE ausleihe_id IN (SELECT id FROM ausleihe WHERE nutzer_id = OLD.id);

    DELETE FROM ausleihe
    WHERE ausleihe_id IN (SELECT id FROM ausleihe WHERE nutzer_id = OLD.id);

    INSERT INTO system_log (aktion, info) VALUES ('Löschen', OLD.name || 'geloescht')
END;

/* Aufgabe 5 */



