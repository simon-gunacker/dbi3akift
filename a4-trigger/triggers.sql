-- 1. Bestandsverwaltung

CREATE TRIGGER trg_ausleihe_bestand
AFTER INSERT ON ausleihe
BEGIN
    SELECT RAISE(ABORT, 'Kein Exemplar verfuegbar')
    WHERE (SELECT bestand FROM medium WHERE id=NEW.medium_id) <=0;

    UPDATE medium SET bestand=bestand-1 WHERE id=NEW.medium_id;
END;

-- AFTER, weil die Bestandsänderung ist eine Folge der Ausleihe.
-- Bei Fehler ABORT auch an die Ausleihe.


-- 2. Überfällige Ausleihen und Mahngebühren
-- Ein Trigger reagiert nur auf Änderungen, nicht auf ein Datum.
-- Deshalb setzt das Skript taeglich.sql einmal am Tag überfällige Ausleihen
-- auf 'gemahnt', und dieser Trigger erstellt dann die Mahnung.

CREATE TRIGGER trg_mahnung_erstellen
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status='gemahnt' AND OLD.status='aktiv'
BEGIN
    INSERT INTO mahnung(ausleihe_id, betrag) VALUES(NEW.id, 6.00);
    UPDATE nutzer SET konto_guthaben=konto_guthaben-6.00 
    WHERE id=NEW.nutzer_id;
END;

CREATE TRIGGER trg_ausleihe_sperren
BEFORE INSERT ON ausleihe
BEGIN
    SELECT RAISE(ABORT, 'Guthaben negativ, Ausleihe gesperrt')
    WHERE (SELECT konto_guthaben FROM nutzer WHERE id=NEW.nutzer_id) <0;
END;


-- 3. Vereinfachte Ausleihe von E-Books

CREATE VIEW ebook_ausleihe AS
SELECT n.name, m.titel, a.rueckgabedatum, NULL AS dauer
FROM nutzer n
JOIN ausleihe a ON a.nutzer_id = n.id
JOIN medium m ON a.medium_id = m.id
WHERE m.typ = 'ebook';

CREATE TRIGGER trg_ebook_ausleihe
INSTEAD OF INSERT ON ebook_ausleihe
BEGIN
    SELECT RAISE(ABORT, 'Nutzer oder E-Book nicht gefunden')
    WHERE (SELECT id FROM nutzer WHERE name = NEW.name) IS NULL
       OR (SELECT id FROM medium WHERE titel = NEW.titel AND typ = 'ebook') IS NULL;

    INSERT INTO ausleihe (nutzer_id, medium_id, rueckgabedatum)
    SELECT n.id, m.id, DATE('now', '+' || NEW.dauer || ' day')
    FROM nutzer n, medium m
    WHERE n.name = NEW.name AND m.titel = NEW.titel AND m.typ = 'ebook';
END;

-- 4. Automatische Aufräumarbeiten
-- Der Nutzer wird nicht gelöscht, sondern nur sein Name entfernt
-- Offene Ausleihen werden 'verloren', weil das Buch nicht zurückkommt

CREATE TRIGGER trg_nutzer_loeschen
BEFORE DELETE ON nutzer
BEGIN
    UPDATE ausleihe SET status = 'verloren'
    WHERE nutzer_id = OLD.id AND status IN ('aktiv', 'gemahnt');

    UPDATE nutzer SET name = 'Geloeschter Nutzer' WHERE id = OLD.id;

    INSERT INTO system_log (aktion, info)
    VALUES ('NUTZER_GELOESCHT', 'Nutzer mit ID: ' || OLD.id || ' anonymisiert');

    SELECT RAISE(IGNORE);
END;

-- 5. Nachvollziehbarkeit von Änderungen
-- Das Löschen von Nutzern wird schon in Teil 4 protokolliert.

CREATE TRIGGER trg_log_ausleihe
AFTER INSERT ON ausleihe
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('AUSLEIHE', 'Nutzer mit ID: ' || NEW.nutzer_id || ' leiht Medium mit ID: ' || NEW.medium_id);
END;

-- Bei der Rückgabe wird der Bestand wieder um 1 größer.
CREATE TRIGGER trg_rueckgabe
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'beendet' AND OLD.status != 'beendet'
BEGIN
    UPDATE medium SET bestand = bestand + 1 WHERE id = NEW.medium_id;

    INSERT INTO system_log (aktion, info)
    VALUES ('RUECKGABE', 'Nutzer mit ID: ' || NEW.nutzer_id || ' gibt Medium mit ID: ' || NEW.medium_id || ' zurueck');
END;

CREATE TRIGGER trg_log_mahnung
AFTER INSERT ON mahnung
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('MAHNUNG', printf('Mahnung ueber %.2f Euro fuer Ausleihe ID: %d', NEW.betrag, NEW.ausleihe_id));
END;

CREATE TRIGGER trg_log_medium_loeschen
AFTER DELETE ON medium
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('MEDIUM_GELOESCHT', 'Medium mit Titel: ' || OLD.titel || ' (ID: ' || OLD.id || ') geloescht');
END;

-- 6. Plausibilitätsprüfung

-- Mahnungen mit 0, negativem oder keinem Betrag werden abgelehnt.
-- Mit CHECK (betrag > 0) in der Tabelle wäre es einfacher
CREATE TRIGGER trg_mahnung_pruefen
BEFORE INSERT ON mahnung
BEGIN
    SELECT RAISE(ABORT, 'Mahngebuehr muss groesser als 0 sein')
    WHERE NEW.betrag <= 0 OR NEW.betrag IS NULL;
END;