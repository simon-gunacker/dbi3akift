## Design Patterns
Das am meist benutzte modell
MVC => Model, View, Controller
Model = alles mit Daten
Controller = Buisnisses logic
View = GUI
- Man kann überall seine speziallisten in ein layer setzen.

Im Model liegt =>
  DBMS (Verwaltet die Datenbanken)
    /\
  Die View muss auf die db zugreifen können ohne das sie select sql nutzen
  - Um das machen zu können macht man eine API (http)
  - Die API soll dann auch keine selects machen können weil dann steht => ORM (Relationales mapping) Für jede Tabelle gibt es eine Klasse

  Full Stack => von Backend bis zum Frontend

## Vorteile
- Ich kann alles verteilen auf Servern 
- Wenn ich für Handy baue kann ich einfach eine neue View bauen und brauche das Backend nicht neu machen

## API
- Macht auch CRUD
  - C = POST
  - R = GET
  - U = PUT/PATCH (PUt = ich möchte einen ganzen datensatz aktualisieren, PATCH ich möchte nur einen Teil)
  - D = DELETE

## Webserver
- Ist nur eine while die auf req, resp lauscht
- socket: Hat immer eine IP und Port
- ? = QueryParams um Parameter mit zugeben
- : Heißt das es Variable ist (Niemals in die URL schreiben, er schickt das im req body mit)
