-- Täglicher Lauf: markiert alle überfälligen Ausleihen als 'gemahnt'.
-- Mahnung und Abbuchung erledigt der Trigger trg_mahnung_erstellen.
-- Ausführen sqlite3 bibliothek.db < taeglich.sql
UPDATE ausleihe SET status = 'gemahnt'
WHERE status = 'aktiv' AND rueckgabedatum < DATE('now');