# Personen-API

Eine einfache API mit Express, Sequelize und SQLite. Damit kann man
Personen lesen, anlegen, ändern und löschen.

## Pakete installieren

```bash
npm install
```

Installiert alles aus der `package.json`:

- `express`: Webserver für die API
- `sequelize`: ORM
- `sqlite3`: Treiber für die Datenbank
- `sequelize-auto`: erzeugt die Models (nur für die Entwicklung)

## DB erstellen

```bash
sqlite3 db.sqlite < schema.sql
```

## Models erzeugen

Die Models liegen schon in `models/`. Neu erzeugen muss man sie nur, wenn
sich die Tabelle ändert:

```bash
npx sequelize-auto -d db.sqlite -e sqlite -t persons -o models --noIndexes --singularize
```

- `-d`: Angabe, wo die Datenbank liegt
- `-e`: Angabe, um welche Art von Datenbank es sich handelt
- `-t`: Angabe, welche Tabelle
- `-o`: Angabe, in welchen Ordner die Models kommen
- `--noIndexes`: keine Indizes erstellen
- `--singularize`: aus Mehrzahl Einzahl machen (`persons` wird zu `person`)

## ORM

`orm.js` stellt die Verbindung zur Datenbank her und registriert das Model
`Person`. Die API braucht dadurch kein eigenes SQL.

## API starten

```bash
npm start
```

Die API läuft dann auf `http://localhost:3000`.

## Endpunkte

| Methode | Pfad           | Funktion             | Status        |
|---------|----------------|----------------------|---------------|
| GET     | `/persons`     | alle Personen lesen  | 200           |
| POST    | `/persons`     | Person anlegen       | 201, 400      |
| PUT     | `/persons/:id` | Person ändern        | 200, 400, 404 |
| DELETE  | `/persons/:id` | Person löschen       | 200, 404      |

- 400: `first` oder `last` fehlt
- 404: Person nicht gefunden

## Testen mit HTTPie

```bash
http :3000/persons
http POST :3000/persons first=Max last=Mustermann
http PUT :3000/persons/1 first=Eva last=Muster
http DELETE :3000/persons/1
```
