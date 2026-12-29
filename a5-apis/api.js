const express = require('express');
const { Person } = require('./orm');

const app = express();

// JSON-Body der Anfrage in req.body umwandeln
app.use(express.json());

// Middleware: first und last müssen im Body stehen
const validate = (req, res, next) => {
    if (!req.body || !req.body.first || !req.body.last) {
        return res.status(400).json({ error: 'first und last sind erforderlich' });
    }
    next();
};

// Alle Personen lesen
app.get('/persons', async (req, res) => {
    res.json(await Person.findAll());
});

// Person anlegen
app.post('/persons', validate, async (req, res) => {
    const { first, last } = req.body;
    const person = await Person.create({ first, last });
    res.status(201).json(person);
});

// Person ändern
app.put('/persons/:id', validate, async (req, res) => {
    const person = await Person.findByPk(req.params.id);
    if (!person) {
        return res.status(404).json({ error: 'Person nicht gefunden' });
    }

    const { first, last } = req.body;
    await person.update({ first, last });
    res.json(person);
});

// Person löschen
app.delete('/persons/:id', async (req, res) => {
    const person = await Person.findByPk(req.params.id);
    if (!person) {
        return res.status(404).json({ error: 'Person nicht gefunden' });
    }

    await person.destroy();
    res.json({ message: 'ok' });
});

app.listen(3000, () => {
    console.log('API läuft auf http://localhost:3000');
});
