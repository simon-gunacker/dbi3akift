## Aufgabe 1:

Ich habe zweit TRIGGER erstellt. Einen mit BEFORE um zu checken ob der bestand unter 0 ist oder nicht. 

Und einen mit AFTER um nach dem INSERT in ausleihe den bestand zu ändern. 

überprüft habe ich meinen Code mit einer 'test' Datenbank mit den vorgegebenen Tables und Testdaten. 
Mit diesen INSERTS und SELECTS wollte ich nachsehen ob meine Idee funktioniert hat. 

INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (1, 2); 
SELECT bestand FROM medium WHERE id = 2;
**output: bestand = 0** 

INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);
**output: Error near line 10: bestand leer**

SELECT COUNT(*) FROM ausleihe;
**output: COUNT 1**

## Aufgabe 2:

Diese Aufgabe hat mir etwas den Kopf zerbrochen.
Ich habe es so gelöst dass ich bei Aufgabe 1 unter check_bestand noch ein WHEN eingabeut habe. Die "sperre" von der gesprochen wird habe ich nicht im status upgedated, da durch den ABORT sowieso der nutzer gesperrt wird. 

getestet habe ich die Aufgabe 2 mit 

INSERT INTO ausleihe (nutzer_id, medium_id) VALUES (2, 2);
SELECT COUNT(*) FROM ausleihe WHERE medium_id = 2;

und 

UPDATE ausleihe SET status = 'beendet' WHERE id = 1;
SELECT id, titel, bestand FROM medium WHERE id = 2;

bei einem bestand von 0 kommt ein Error, sobald der bestand wieder aufgefüllt wird wird alles genau angezeigt.

Dafür musst ich den CHECk constraint aus der vorgegebenen Datenbank entfernen

## Aufgabe 3:

Ich habe einen neuen Table erstellt der als das Formular in der Angabe fungiert. Dazu NOT NULL damit etwas eingetragen werden muss.

Mein TRIGGER überprüft ob etwas in dieser Tabelle eingetragen wurde und ändert automatisch den Rest in ausleihen um. Einziges Problem welches ich habe ist: Was passiert wenn nur eine der drei eingefügt wird? Funktioniert der Trigger dann trotzdem?

Mit einem CASE habe ich checken lassen ob der titel wirklich ein Ebook ist und ein ABORT eingefügt falls dem nicht so ist.

Das sind meine test INSERTS:

INSERT INTO ebook_formular VALUES ('Anna Muster', 'Digitale Welten', 7); 

INSERT INTO ebook_formular VALUES ('Anna Muster', 'Der Zauberberg', 7); 
**output: Error near line 18: Kein E-Book mit diesem Titel vorhanden.**

INSERT INTO ebook_formular VALUES ('Anna Muster', 'Digitale Welten', -5);
**output: Error near line 19: CHECK constraint failed: dauer > 0**


SELECT * FROM ausleihe;

## Aufgabe 4:

## Aufgabe 6:

Um einen Mahnunngsbeitrag von 0 bis negativ zu verhindern habe ich einen CHECK constraint in die mahnungs-Table eingefügt
welche nachsieht, ob die eingefügten Beiträge über 0 liegen.
