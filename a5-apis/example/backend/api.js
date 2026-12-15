const { Person } = require('./orm')

const express = require('express')


const app = express()

app.use(express.json())

const validate = (req, res, next) => {
    const body = req.body
    const errors = []

    if (!body) {
        return res.status(400).json({errors: ['Body missing!']})
    }
    next()
}

const convert = (req) => {
    req.body = {
        id: req.body.id.trim(),
        first: req.body.first.trim(),
        last: req.body.last.trim()
    }
    next()
}




app.get('/persons', validate, convert, async (req, res) => {

    res.json(await Person.findAll());

})

app.post('/persons', validate, convert, (req, res) => {
    res.send("Hello World");
})

app.put('/persons/:id', (req, res) => {
    res.send("Hello World");
})


app.delete('/persons/:id', (req, res) => {
    res.send("Hello World");
})

app.listen(3000, '127.0.0.1', error => {
    console.log(error);
    process.exitCode = 1;
})