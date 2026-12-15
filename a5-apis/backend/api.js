const express = require('express')
const { Person } = require('./orm')
const { json } = require('sequelize')

const app = express()
app.use(express.json())

// routing
app.get('/', (req, resp) => {})

app.get('/persons', async (req, resp) => {
    resp.json(await Person.findAll());
})

app.post('/persons', (req, resp) => {
    resp.send("test");
})

app.put('/persons/:id', (req, resp) => {
    resp.send("Hallo world");
})

app.delete('/persons/:id', (req, resp) => { // `:` means variable
    resp.send("Hallo world");
})


app.listen(3000, '127.0.0.1', error => {
    console.error(error);
    process.exitCode = 1;
    return;
})