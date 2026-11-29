-- AUFGABE 6
CREATE TRIGGER trg_mahnung_bi_betrag_pruefen
BEFORE INSERT ON mahnung
FOR EACH ROW
WHEN NEW.betrag <= 0 OR NEW.betrag IS NULL
BEGIN
    SELECT RAISE(ABORT, 'Mahngebühren kleiner oder gleich 0€');
END;

CREATE TRIGGER trg_mahnung_bu_betrag_pruefen
BEFORE UPDATE OF betrag ON mahnung
FOR EACH ROW
WHEN NEW.betrag <= 0 OR NEW.betrag IS NULL
BEGIN
    SELECT RAISE(ABORT, 'Mahngebühren kleiner oder gleich 0€');
END;

-- AUFGABE 1
-- Prüfen, ob ein Exemplar verfügbar ist
CREATE TRIGGER trg_ausleihe_bi_bestand_pruefen
BEFORE INSERT ON ausleihe
FOR EACH ROW
WHEN (SELECT bestand FROM medium WHERE id = NEW.medium_id) < 1
  OR (SELECT bestand FROM medium WHERE id = NEW.medium_id) IS NULL
BEGIN
    SELECT RAISE(ABORT, 'Medium nicht verfügbar');
END;

-- Bestand verringern
CREATE TRIGGER trg_ausleihe_ai_bestand_verringern
AFTER INSERT ON ausleihe
FOR EACH ROW
BEGIN
    -- AUFGABE 5
    UPDATE medium SET bestand = bestand-1 WHERE id = NEW.medium_id;
    INSERT INTO system_log (aktion, info)
    VALUES ('ausleihe', 'Ausleihe ' || NEW.id || ' Nutzer ' || NEW.nutzer_id || ' leiht Medium ' || NEW.medium_id);
END;

-- Rückgabe
CREATE TRIGGER trg_ausleihe_au_rueckgabe_bestand
AFTER UPDATE OF status ON ausleihe
FOR EACH ROW
WHEN OLD.status != 'beendet' AND NEW.status == 'beendet'
BEGIN
    UPDATE medium SET bestand = bestand+1 WHERE id = NEW.medium_id;
    -- AUFGABE 5
    INSERT INTO system_log (aktion, info)
    VALUES ('rueckgabe','Ausleihe ' || NEW.id || ' Nutzer ' || NEW.nutzer_id || ' gibt Medium ' || NEW.medium_id || ' zurück.');
END;

-- AUFGABE 4
CREATE TRIGGER trg_nutzer_bd_aufraeumen
BEFORE DELETE ON nutzer
FOR EACH ROW
BEGIN
    -- 1. Mahnungen (zeigen auf ausleihe)
    DELETE FROM mahnung
    WHERE ausleihe_id IN (SELECT id FROM ausleihe WHERE nutzer_id = OLD.id);

    -- 2. Ausleihen (zeigen auf nutzer)
    DELETE FROM ausleihe WHERE nutzer_id = OLD.id;

    -- 3. Log (AUFGABE 5)
    INSERT INTO system_log (aktion, info)
    VALUES ('nutzer_geloescht', 'Nutzer ' || OLD.id || ' gelöscht');
END;


-- AUFGABE 5: Löschen von Medien
-- Erfolgreiches Löschen loggen
CREATE TRIGGER trg_medium_ad_log
AFTER DELETE ON medium
FOR EACH ROW
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('medium_geloescht', 'Medium ' || OLD.id || ' gelöscht');
END;

-- AUFGABE 2
-- Schritt 1: Mahnung erfassen, wenn Ausleihe überfällig gemeldet wird
CREATE TRIGGER trg_ausleihe_au_mahnung
AFTER UPDATE OF status ON ausleihe
FOR EACH ROW
WHEN OLD.status != 'gemahnt' AND NEW.status == 'gemahnt'
BEGIN
    INSERT INTO mahnung (ausleihe_id, betrag) VALUES (NEW.id, 3.5);
END;

-- Schritt 2: Betrag vom Guthaben abziehen
CREATE TRIGGER trg_mahnung_ai_guthaben
AFTER INSERT ON mahnung
FOR EACH ROW
BEGIN
    UPDATE nutzer SET konto_guthaben = konto_guthaben - NEW.betrag
    WHERE id = (SELECT nutzer_id FROM ausleihe WHERE id = NEW.ausleihe_id);

    -- AUFGABE 5
    INSERT INTO system_log (aktion, info)
    VALUES ('gemahnt', 'Mahnung ' || NEW.id || ' zu Ausleihe ' || NEW.ausleihe_id || ': ' || NEW.betrag || ' €');
END;

-- Schritt 3: Gesperrte Nutzer dürfen nicht ausleihen
CREATE TRIGGER trg_ausleihe_bi_sperre_pruefen
BEFORE INSERT ON ausleihe
FOR EACH ROW
WHEN (SELECT konto_guthaben FROM nutzer WHERE id = NEW.nutzer_id) < 0
BEGIN
    SELECT RAISE(ABORT, 'Gesperrter Nutzer');
END;
