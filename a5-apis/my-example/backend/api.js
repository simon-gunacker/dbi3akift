const express = require('express');
const { Person } = require('./orm');

const app = express();

// const greet = () => console.log('HI');

// damit kann man jeder aktion eine funktion
// hinzufügen
// app.use(greet);

app.get('/', (req,res) => {
    res.send('hello');
});

app.get('/persons', async (req,res) => {
    res.json(await Person.findAll());
});

app.post('/persons', (req,res) => {
    res.send('hello');
});

app.put('/persons/:id', (req,res) => {
    res.send('hello');
});

app.delete('/persons/:id', async (req,res) => {
    res.json(await Person.findAll());
});

app.listen(3000, '127.0.0.1', () => console.log('Listening on 3000'));


