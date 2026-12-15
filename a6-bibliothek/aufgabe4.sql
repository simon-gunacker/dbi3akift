PRAGMA foreign_keys = ON;
---======3FN: Es hat zutun mit den Felder, wein  ein Felder ist mit andere Felder verbunden; dann bracht man eine neue Tabelle.
---hier es gibt die Felder plz und ort die beide verbinden sind, deswegen muss man beide in andere Tabelle ertellen.

CREATE TABLE IF NOT EXISTS mitglied(
mitglied_id INTEGER NOT NULL PRIMARY KEY,
idx INTEGER,
vorname text,
nachname text,
email text,
telefon text,
strasse text,
plz text,
mitglied_seit date,
status text,
offene_gebuehren real,
FOREIGN KEY(plz) REFERENCES ort(plz)
);

CREATE TABLE IF NOT EXISTS ort(
plz text NOT NULL PRIMARY KEY,
ort text
);

CREATE TABLE IF NOT EXISTS buchexemplar(
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
regalstandort text,
zustand text,
verfuegbar INTEGER,
PRIMARY KEY(isbn, exemplar_nr),
FOREIGN KEY(isbn) REFERENCES buch(isbn)   
);
---===3NF hier in es wird auch die 3 NF verletzt; dass Feld verlagsort
---vom Feld verlagsname adhängt (verlagsname -> verlagort).
---Deshalb habe ich die Tabelle  verlag erstellt 
CREATE TABLE IF NOT EXISTS buch(
isbn text,
erscheinungsjahr INTEGER,
titel text,
kategorie text,
verlag_id INTEGER,
PRIMARY KEY(isbn),
FOREIGN KEY(verlag_id)REFERENCES verlag(verlag_id)
);

CREATE TABLE IF NOT EXISTS verlag(
verlag_id INTEGER NOT NULL PRIMARY KEY,
verlagsname text,
verlagsort text
);


CREATE TABLE IF NOT EXISTS buch_autor(
isbn text,
autor_id INTEGER,
PRIMARY KEY(isbn, autor_id),
FOREIGN KEY(isbn)REFERENCES buch(isbn),
FOREIGN KEY(autor_id) REFERENCES autor(autor_id)
);


CREATE TABLE IF NOT EXISTS autor(
autor_id INTEGER NOT NULL PRIMARY KEY,
name text
);


CREATE TABLE IF NOT EXISTS auditlog(
log_id INTEGER NOT NULL PRIMARY KEY,
idx integer,
tabelle text,
aktion text,
datensatz_id text,
alter_wert text,
neuer_wert text,
zeitstempel datetime,
benutzer text
);

---3NF hier die Tabelle ausleihe verletzt den 3NF, weil die Felden bearbeiter_name,
--bearbeiter_abt  verwinden mit den andern sind. Deswegen erstelle ich eine neue Tabelle  bearbeiter an.
---Eine bearbeite hat viele ausleihe 1:n
CREATE TABLE IF NOT EXISTS ausleihe(
ausleih_id INTEGER NOT NULL PRIMARY KEY,
mitglied_id INTEGER,
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
ausleihdatum DATE,
faelligkeitsdatum DATE,
rueckgabedatum DATE,
mahngebuehr REAL,
bearbeiter_id INTEGER,
FOREIGN KEY(mitglied_id)REFERENCES mitglied(mitglied_id),
FOREIGN KEY(isbn, exemplar_nr)REFERENCES buchexemplar(isbn, exemplar_nr),
FOREIGN KEY(bearbeiter_id) REFERENCES bearbeiter(bearbeiter_id)
);

CREATE TABLE IF NOT EXISTS bearbeiter(
bearbeiter_id INTEGER NOT NULL PRIMARY KEY,
bearbeiter_name text,
bearbeiter_abt text
);

CREATE TABLE IF NOT EXISTS reservierung(
reservierung_id INTEGER NOT NULL PRIMARY KEY,
mitglied_id INTEGER,
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
reserviert_am DATE,
gueltig_bis DATE,
status text,
FOREIGN KEY(mitglied_id) REFERENCES mitglied(mitglied_id)
--FOREIGN KEY(isbn, exemplar_nr) REFERENCES buchexemplar(isbn, exemplar_nr)
);

