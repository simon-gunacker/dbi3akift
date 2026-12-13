# Begründungen für Änderungen

## Aufgabe 2

Das Attribut Autoren verletzt die erste Normalform, weil ein Autor aus einem Vornamen und einen Nachnahmen besteht und mehrere Autoren in diese Spalte kommen könnten und diese laut der aktuellen Tabelle alles in eine Zeile geschrieben werden soll.

Stattdessen habe ich eine neue Tabelle "Autor" mit den Attributen "index", "Vorname" und "Nachname" erstellt, die eine "many to many" Beziehnung zu Buchexemplar hat.

