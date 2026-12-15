const express = require('express')
const { Person } = require('./oms')

const app = express()
app.use(express.json())

app.get('/', (req, res) => {
})

app.get('/persons', async (req, res) => {
    res.json(await Person.findAll());
})

app.post('/persons', (req, res) => {
    // convert request to json
    res.send("Hallo Welt");
})

app.put('/persons/:id', (req, res) => {
    // convert request to json
    res.send("Hallo Welt");
})

app.delete('/persons/:id', (req, res) => {
    res.send("Hallo Welt");
})

app.listen(3000, '127.0.0.1', error => {
    console.error(error);
    process.exitCode = 1;
    return;
})