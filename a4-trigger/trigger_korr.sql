
--Bestandsverwaltung

CREATE TRIGGER IF NOT EXISTS trigger_bestandcheck
BEFORE INSERT ON ausleihe
FOR EACH ROW
WHEN (SELECT typ FROM medium WHERE id = NEW.medium_id) = 'buch'
AND (SELECT bestand FROM medium WHERE id = NEW.medium_id) <= 0
BEGIN
    SELECT RAISE(ABORT, 'Kein Bestand vorhanden');
END;


CREATE TRIGGER IF NOT EXISTS trigger_bestand_reduzieren
AFTER INSERT ON ausleihe
FOR EACH ROW
WHEN (SELECT typ FROM medium WHERE id = NEW.medium_id) = 'buch'
BEGIN
    UPDATE medium
    SET bestand = bestand - 1
    WHERE id = NEW.medium_id;
END;


CREATE TRIGGER IF NOT EXISTS trigger_bestand_erhoehen
AFTER UPDATE OF status ON ausleihe
FOR EACH ROW
WHEN NEW.status = 'beendet'
AND OLD.status != 'beendet'
AND (SELECT typ FROM medium WHERE id = NEW.medium_id) = 'buch'
BEGIN
    UPDATE medium
    SET bestand = bestand + 1
    WHERE id = NEW.medium_id;
END;


--Überfällige Ausleihen und Mahngebühren

CREATE TRIGGER IF NOT EXISTS trigger_mahnung
AFTER UPDATE OF status ON ausleihe
FOR EACH ROW
WHEN NEW.status = 'gemahnt'
AND OLD.status = 'aktiv'
BEGIN

    INSERT INTO mahnung
    (ausleihe_id, betrag, datum)
    VALUES (NEW.id, 5.10, DATE('now'));

    UPDATE nutzer
    SET konto_guthaben = konto_guthaben - 5.10
    WHERE id = NEW.nutzer_id;

END;


-- Überfällige Ausleihen überprüfen
-- Diesen Befehl bei Bedarf ausführen

UPDATE ausleihe
SET status = 'gemahnt'
WHERE status = 'aktiv'
AND DATE(rueckgabedatum) < DATE('now');


--Nutzer sperren wenn Guthaben negativ ist

CREATE TRIGGER IF NOT EXISTS trigger_sperrung
AFTER UPDATE OF konto_guthaben ON nutzer
FOR EACH ROW
WHEN NEW.konto_guthaben < 0
BEGIN

    UPDATE ausleihe
    SET status = 'gesperrt'
    WHERE nutzer_id = NEW.id
    AND status = 'aktiv';

END;


--Neue Ausleihen verhindern wenn Nutzer gesperrt ist

CREATE TRIGGER IF NOT EXISTS trigger_gesperrt
BEFORE INSERT ON ausleihe
FOR EACH ROW
WHEN (SELECT konto_guthaben
      FROM nutzer
      WHERE id = NEW.nutzer_id) < 0
BEGIN
    SELECT RAISE(ABORT, 'Nutzer ist gesperrt');
END;


--Nutzer löschen und abhängige Daten entfernen

CREATE TRIGGER IF NOT EXISTS trigger_nutzer_loeschen
BEFORE DELETE ON nutzer
FOR EACH ROW
BEGIN

    DELETE FROM mahnung
    WHERE ausleihe_id IN (
        SELECT id FROM ausleihe
        WHERE nutzer_id = OLD.id
    );

    DELETE FROM ausleihe
    WHERE nutzer_id = OLD.id;

    INSERT INTO system_log (aktion, info)
    VALUES (
        'NUTZER_GELOESCHT',
        'ID: ' || OLD.id || ', Name: ' || OLD.name
    );

END;


--Neue Ausleihen protokollieren

CREATE TRIGGER IF NOT EXISTS log_ausleihe_neu
AFTER INSERT ON ausleihe
FOR EACH ROW
BEGIN

    INSERT INTO system_log (aktion, info)
    VALUES (
        'AUSLEIHE_NEU',
        'ausleihe_id=' || NEW.id
    );

END;


--Rückgaben protokollieren

CREATE TRIGGER IF NOT EXISTS log_ausleihe_rueckgabe
AFTER UPDATE OF status ON ausleihe
FOR EACH ROW
WHEN NEW.status = 'beendet'
AND OLD.status != 'beendet'
BEGIN

    INSERT INTO system_log (aktion, info)
    VALUES (
        'AUSLEIHE_RUECKGABE',
        'ausleihe_id=' || NEW.id
    );

END;


--Neue Mahnungen protokollieren

CREATE TRIGGER IF NOT EXISTS log_mahnung_neu
AFTER INSERT ON mahnung
FOR EACH ROW
BEGIN

    INSERT INTO system_log (aktion, info)
    VALUES (
        'MAHNUNG_NEU',
        'mahnung_id=' || NEW.id ||
        ', ausleihe_id=' || NEW.ausleihe_id
    );

END;


--Gelöschte Medien protokollieren

CREATE TRIGGER IF NOT EXISTS log_medium_geloescht
BEFORE DELETE ON medium
FOR EACH ROW
BEGIN

    INSERT INTO system_log (aktion, info)
    VALUES (
        'MEDIUM_GELOESCHT',
        'medium_id=' || OLD.id
    );

END;


--E-Book Ausleihe mit einer View

CREATE VIEW ebook_ausleihe AS
SELECT
    NULL AS nutzername,
    NULL AS titel,
    NULL AS dauer
WHERE 0;


CREATE TRIGGER IF NOT EXISTS trigger_ebook_ausleihe
INSTEAD OF INSERT ON ebook_ausleihe
FOR EACH ROW
BEGIN


    INSERT INTO ausleihe (
        nutzer_id,
        medium_id,
        startdatum,
        rueckgabedatum,
        status
    )
    VALUES (
        (SELECT id FROM nutzer
         WHERE name = NEW.nutzername),

        (SELECT id FROM medium
         WHERE titel = NEW.titel
         AND typ = 'ebook'),

        DATE('now'),
        DATE('now', '+' || NEW.dauer || ' days'),
        'aktiv'
    );

END;
