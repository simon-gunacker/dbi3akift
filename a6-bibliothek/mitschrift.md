## 1. NF (atomare Werte)

- Eine Ausleihe kann mehrere Bearbeiter haben, daher die neue Tabelle mit "rolle"
- index ist redundant weil wir bereits eine id haben, deshalb hab ichs rausgelöscht
- Autoren gibt es auch öfter. Ein Autor kann mehrere Bücher schreiben. Daher die Trennung mit buch_autor -> autor

## 2. NF (kein Attribut hängt nur von einem Teil des Schlüssels ab)

- Bei 5 Exemplaren desselben Buchs würden 5-mal derselbe Titel stehen, deshalb die eigene Exemplar-Tabelle
- Dasselbe mit einem Regal, dort können mehrere Bücher sein und ist auch nur von exemplar_id abhängig

## 3. NF (keine transitiven Abhängigkeiten)

- Verlagsort hängt von Verlagsname ab, nicht von der ISBN. Deshalb gibt es die Tabelle verlag
- Ort hängt von der PLZ ab, deshalb die Tabelle ort
- Bearbeiter_abt hängt vom Bearbeiter ab, nicht von der Ausleihe. Deshalb habe ich die Tabellen mitarbeiter und abteilung erstelt und verbunden