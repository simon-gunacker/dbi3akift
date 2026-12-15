PRAGMA foreign_keys = ON;


CREATE TABLE IF NOT EXISTS mitglied(
mitglied_id INTEGER NOT NULL PRIMARY KEY,
idx INTEGER,
vorname text,
nachname text,
email text,
telefon text,
strasse text,
plz text,
ort text,
mitglied_seit date,
status text,
offene_gebuehren real
);
---============================
---Aufgabe 2:1 Normaleform (1NF)
---=============================
---Änderung 1: Ich habe den Spalten "autoren" aus buchexemplar entfernt, weil sie mehrere Wehrte in einen Zelle enthält(nich automat)
---es  di 1  NF verletzt.

CREATE TABLE IF NOT EXISTS buchexemplar(
isbn text,
exemplar_nr INTEGER,
idx INTEGER,
erscheinungsjahr INTEGER,
verlagsname text,
verlagsort text,
titel text,
kategorie text,
regalstandort text,
zustand text,
verfuegbar INTEGER,
PRIMARY KEY(isbn, exemplar_nr)
);

CREATE TABLE IF NOT EXISTS buchexemplar_autor(
isbn text,
exemplar_nr INTEGER,
autor_id INTEGER,
name text,
FOREIGN KEY(isbn, exemplar_nr)REFERENCES buchexemplar(isbn, exemplar_nr),
FOREIGN KEY(autor_id) REFERENCES autor(autor_id)
);
---2 Änderung: Ich habe die buch tabelle ertellt, aber ich habe gemercht, das die  verbindung mit buchexemplar Tabelle ist n:m
---deswegen habe ich eine Mitte Tabelle buchexemplar_buch estellt.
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
bearbeiter_name text,
bearbeiter_abt text,
FOREIGN KEY(mitglied_id)REFERENCES mitglied(mitglied_id),
FOREIGN KEY(isbn, exemplar_nr)REFERENCES buchexemplar(isbn, exemplar_nr)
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

