PRAGMA foreign_keys = ON;

---------------------------
-- 1. Bestandsverwaltung --
---------------------------

-- Ist Medium verfügbar? Wenn nicht RAISE ABORT
CREATE TRIGGER trigger_ausleihe_bestand_pruefen
BEFORE INSERT ON ausleihe
WHEN COALESCE ((SELECT bestand FROM medium WHERE id = NEW.medium_id), 0) <= 0
BEGIN
    SELECT RAISE(ABORT, 'Ausleihen nicht möglich: Medium nicht verfügbar (Bestand 0)');
END;

-- Nach ausleihen: Bestand -1
CREATE TRIGGER trigger_ausleihe_bestand_minus
AFTER INSERT ON ausleihe
BEGIN
    UPDATE medium SET bestand = bestand - 1 WHERE id = NEW.medium_id;
END;

-- Rückgabe: Status beendet & Bestand +1
CREATE TRIGGER trigger_rueckgabe_bestand_plus
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'beendet' AND OLD.status != 'beendet'
BEGIN
    UPDATE medium SET bestand = bestand + 1 WHERE id = NEW.medium_id;
END;

---------------------------------------------------
-- 2. Überfällige Ausleihen und Mahngebühren     --
--    Mahngebühr 0.30€/Tag wie bei Stadtbib Graz --
--    bzw. Mahngebühr fix 10.00 Euro             --
---------------------------------------------------

-- Ausleihe überfällig, dann Mahnung

CREATE TRIGGER trigger_ausleihe_mahnung
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'gemahnt' AND OLD.status != 'gemahnt'
BEGIN
    INSERT INTO mahnung (ausleihe_id, betrag) 
    VALUES (NEW.id, 10.00);

    UPDATE nutzer 
    SET konto_guthaben = konto_guthaben - 10.00
    WHERE id = NEW.nutzer_id;
End;

/* Mit flexibler Gebühr würds auch gehen, aber dafür müsste regelmäßig von außen ein Update angestoßen werden.
So würds also nur sobald die Mahnung geschrieben wird, zB 10 Tage nach Rückgabefrist individuell berechnen:

CREATE TRIGGER trigger_ausleihe_mahnung
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'gemahnt' AND OLD.status != 'gemahnt'
BEGIN
    INSERT INTO mahnung (ausleihe_id, betrag) 
    VALUES (NEW.id, ROUND(CAST((julianday('now') - julianday(NEW.rueckgabedatum))AS INTEGER) * 0.30, 2));

    UPDATE nutzer 
    SET konto_guthaben = konto_guthaben - ROUND((CAST((julianday('now') - julianday(NEW.rueckgabedatum))AS INTEGER) * 0.30), 2)
    WHERE id = NEW.nutzer_id;
End;

Statt Datum doppelt holen würds auch so gehen:

CREATE TRIGGER trigger_ausleihe_mahnung
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'gemahnt' AND OLD.status != 'gemahnt'
BEGIN
    INSERT INTO mahnung (ausleihe_id, betrag)
    VALUES (NEW.id, ROUND(CAST(julianday('now') - julianday(NEW.rueckgabedatum) AS INTEGER) * 0.30), 2));

    UPDATE nutzer
    SET konto_guthaben = konto_guthaben - (SELECT betrag
                                           FROM mahnung
                                           WHERE id = last_insert_rowid())
    WHERE id = NEW.nutzer_id;
*/

-- Nutzer hat unter 0 EUR Guthaben, wird gesperrt
CREATE TRIGGER trigger_konto_guthaben_kleiner_null
BEFORE INSERT ON ausleihe
WHEN COALESCE ((SELECT konto_guthaben FROM nutzer WHERE id = NEW.nutzer_id), 0) < 0
BEGIN
    SELECT RAISE(ABORT, 'Ausleihen nicht möglich: Guthaben negativ, Konto gesperrt');
END;

--------------------------------------
-- 3. Vereinfachte Ausleihe e-Books --
--------------------------------------

-- View für vereinfachte Abfrage
CREATE VIEW view_ebook_ausleihe AS
SELECT n.name AS nutzername, 
       m.titel AS titel, 
       CAST(julianday(a.rueckgabedatum) - julianday(a.startdatum) AS INTEGER) AS dauer
FROM ausleihe a
JOIN nutzer n ON n.id = a.nutzer_id
JOIN medium m ON m.id = a.medium_id
WHERE m.typ = 'ebook';

-- INSERT auf View abfangen mit Trigger und dafür eine echte Ausleihe anlegen
CREATE TRIGGER trigger_ebook_ausleihe_view
INSTEAD OF INSERT ON view_ebook_ausleihe
BEGIN
    SELECT RAISE(ABORT, 'E-Book-Ausleihe nicht möglich: Nutzer nicht gefunden')
    WHERE NOT EXISTS (SELECT id FROM nutzer WHERE name = NEW.nutzername);

    SELECT RAISE(ABORT, 'E-Book-Ausleihe nicht möglich: kein E-Book mit diesem Titel')
    WHERE NOT EXISTS (SELECT id FROM medium WHERE titel = NEW.titel AND typ = 'ebook');

    INSERT INTO ausleihe (nutzer_id, medium_id, rueckgabedatum)
    VALUES (
        (SELECT id FROM nutzer WHERE name = NEW.nutzername),
        (SELECT id FROM medium WHERE titel = NEW.titel AND typ = 'ebook'),
        DATE('now', '+' || NEW.dauer || ' day')
    );
END;

-------------------------------------
-- 4. Automatische Aufräumarbeiten --
-------------------------------------

-- Vor dem Löschen eines Nutzers werden zugehörige Daten gelöscht
CREATE TRIGGER trigger_nutzer_loeschen
BEFORE DELETE ON nutzer
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES(
        'nutzer_geloescht',
        'Nutzer ' || OLD.id || ' geloescht: '
        || (SELECT COUNT(*) FROM ausleihe WHERE nutzer_id = OLD.id) || ' Ausleihe(n), '
        || (SELECT COUNT(*) FROM mahnung WHERE ausleihe_id
                            IN (SELECT id FROM ausleihe WHERE nutzer_id = OLD.id)) || ' Mahnunge(n) entfernt'
    );

    UPDATE medium
    SET bestand = bestand + (SELECT COUNT(*) FROM ausleihe
                             WHERE medium_id = medium.id
                             AND nutzer_id = OLD.id
                             AND status != 'beendet')
    WHERE id IN (SELECT medium_id FROM ausleihe WHERE nutzer_id = old.id AND status != 'beendet');

    DELETE FROM mahnung
    WHERE ausleihe_id IN (SELECT id FROM ausleihe WHERE nutzer_id = OLD.id);

    DELETE FROM ausleihe
    WHERE nutzer_id = OLD.id;
END;

---------------------------------------
-- 5. Nachvollziehbarkeit Änderungen --
---------------------------------------

-- Neue Ausleihe protokollieren
CREATE TRIGGER trigger_log_ausleihe
AFTER INSERT ON ausleihe
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('ausleihe',
            'Ausleihe ' || NEW.id || ': Nutzer ' || NEW.nutzer_id || ', Medium ' || NEW.medium_id || ', Rückgabe bis ' || NEW.rueckgabedatum);
END;

-- Rückgabe protokollieren
CREATE TRIGGER trigger_log_rueckgabe
AFTER UPDATE OF status ON ausleihe
WHEN NEW.status = 'beendet' AND OLD.status != 'beendet'
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('rueckgabe',
            'Ausleihe ' || NEW.id || ': Nutzer ' || NEW.nutzer_id || ', Medium ' || NEW.medium_id);
END;

-- Mahnung protokollieren
CREATE TRIGGER trigger_log_mahnung
AFTER INSERT ON mahnung
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('mahnung',
            'Mahnung ' || NEW.id || ': Ausleihe ' || NEW.ausleihe_id || ', Betrag ' || NEW.betrag || ' EUR');
END;

-- Löschen von Medium protokollieren
CREATE TRIGGER trigger_log_medium_loeschen
AFTER DELETE ON medium
BEGIN
    INSERT INTO system_log (aktion, info)
    VALUES ('medium_geloescht',
            'Medium ' || OLD.id || ' (' || OLD.titel || ') gelöscht');
END;

------------------------------
-- 6. Plausibilitätsprüfung --
------------------------------

-- Keine Mahnung mit 0 EUR oder negativem Betrag anlegen
CREATE TRIGGER trigger_mahnung_betrag_pruefen_insert
BEFORE INSERT ON mahnung
WHEN NEW.betrag IS NULL OR NEW.betrag <= 0
BEGIN
    SELECT RAISE(ABORT, "Mahnung nicht möglich: Betrag muss höher als 0 EUR sein");
END;

-- Nachträglich Mahnung nicht auf Betrag 0 EUR oder weniger ändern
CREATE TRIGGER trigger_mahnung_betrag_pruefen_update
BEFORE UPDATE OF betrag ON mahnung
WHEN NEW.betrag IS NULL OR NEW.betrag <= 0
BEGIN
    SELECT RAISE(ABORT, 'Mahnbetrag muss größer 0.00 EUR sein!');
END;