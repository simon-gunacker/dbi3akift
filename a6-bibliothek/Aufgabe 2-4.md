# Begründungen für Änderungen

## Aufgabe 2

Das Attribut "Autoren" verletzt die erste Normalform, weil "Autoren" aus einem Vornamen und einen Nachnahmen besteht und mehrere Autoren in diese Spalte kommen könnten und diese laut der aktuellen Tabelle alles in eine Zeile geschrieben werden soll.

Stattdessen habe ich eine neue Tabelle "Autor" mit den Attributen "index", "Vorname" und "Nachname" erstellt, die eine "many to many" Beziehnung zu Buchexemplar hat.

## Aufgabe 3

In der Tabelle "Buchexemplar" wird die zweite Normalform verletzt, da manche Eigenschaften vom Buch (ISBN) abhängen, und manche nur von einer Variante des Buches (Exemplar-Nr.) abhängen.

Deswegen habe ich aus der Tabelle "Buchexemplar" gewisse Attribute herausgenommen, die nur abhängig vom "ISBN" sind, und mit denen eine neue Tabelle "Buch" erstellt. Diese hat eine "one to many" Beziehung zur Tabelle Buchexemplar.


## Aufgabe 4

In der Tabelle "Mitglied" wird die dritte Normalform verletzt, da der Ort von der Postleitzahl abhängt und somit nur eine transitive Abhängigkeit zu Mitglied hat. 

Darum habe ich eine neue Tabelle "Postleitzahl" erstellt, die dazugehörenden Attribute von "Mitglied" hier reingegeben, und ihr eine "one to many" Beziehung zu "Mitglied" gegeben.   
  

Die Tabelle "Ausleihe" verletzt auch die dritte Normalform, da die Bearbeiter Abteilung vom Bearbeiter Name abhängt.

Auch hier habe ich eine neue Tabelle "Bearbeiter" mit den herausgenommenen Attributen von "Ausleihe" erstellt, und ihr eine "many to one" Beziehnung zu "Ausleihe" gegeben. 


Die Tabelle "Buch" verletzt auch die dritte Normalform, da der Verlagsort vom Verlagsnamen abhängig ist. Hier ist auch wieder die Lösung die Verlagsattribute in eine neue Tabelle "Verlag" zu geben, die eine "one to many" Beziehung zu der Tabelle "Buch" hat.