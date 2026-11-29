CREATE TRIGGER trg_ausleihe
AFTER INSERT ON ausleihe
BEGIN
    UPDATE medium 
    SET bestand = bestand - 1
    WHERE id = NEW.medium_id;

    INSERT INTO system_log (aktion, info)
    VALUES ('ausleihe', 
            'Nutzer ' || NEW.nutzer_id || ' leiht Medium ' || NEW.medium_id);
END;

CREATE TRIGGER trg_rueckgabe
AFTER UPDATE OF status ON ausleihe
WHEN OLD.status != NEW.status
AND NEW.status = 'beendet'
BEGIN
    UPDATE medium
    SET bestand = bestand + 1
    WHERE id = NEW.medium_id;

    INSERT INTO system_log (aktion, info)
    VALUES ('rueckgabe',
            'Ausleihe ' || NEW.id || ' zurueckgegeben');
END;
    