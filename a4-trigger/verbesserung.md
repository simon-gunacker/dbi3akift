## Muster Lösung
- Zuerst mal alle nummern durch gehen und überlegen was hier gebraucht wird
- Auch schon das Technische bischen an schreiben
- Beim Programmieren soll man dann nicht mehr denken müssen
- Annahmen treffen
- Die Annahmen sollen nicht die NF verletzen
- Wenn etwas nicht geht in DB dann man soll den Kunden eine Lösung liefern

**Mahnung**
```sql
INSERT INTO mahnung(ausleihe_id, betrag)
  SELECT id, (DATE() - Rückgabedatum) * 1.50 AS Mahngebühren
  FROM ausleihe
  WHERE Rückgabedatum < DATE()
  AND status = 'aktiv'
ON CONFLICT DO
  UPDATE mahnung
  SET betrag = (Date() - Rückgabedatum) * 1.50 AS Mahngebühren
  WHERE id = NEW.mahnung_id
```
UPSERT: 'Mach einen Insert und wenn es schon die zeile gibt dann mach update'

**E-Books**
- Kopie von der ausleihe machen einen tmp
  - Die Constrains löschen
- Dann einfach alles rüber kopieren von der alten in die neue
- Dann löschen
- Dann umbennen
- RAISE(IGNORE) => Um den ersten Insert nicht geschehen zu lassen

- **PostgresSQL**
  - Man schreibt keine FOREIGN KEY in die Tabelle
  - Damit kann man sie schnell ausschalten und wieder einschalten
```sql
  ALTER TABLE tmp
  ADD CONSTRAINT fk_nutzer
  FOREIGN KEY (nutzer_id) REFERENCES nutzer(id)

  ALTER TABLE tmp
  ADD CONSTRAINT fk_medium
  FOREIGN KEY (medium_id) REFERENCES medium(id)
```


### Ideen
- Die Datein name mit nummer beschriften für die Reihenfolge
