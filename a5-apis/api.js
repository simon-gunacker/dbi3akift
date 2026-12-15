const express = require('express')
const { Person } = require('./orm')

const app = express()

const convert = () {}

app.use(express.json)

app.listen(3000, '127.0.0.1', error => {
  // Der erste Error ist der Funktions name
  console.error(error);
  process.exitCode = 1;
})

// Die Callback Function muss wissen was sie bruacht und was sie ausgibt, wenn ich es schreibe
app.get('/', (req, res) => {
  res.send("Hallo Welt");
}) 

app.get('/persons', validate, convert,  async (req, res) => {
  // convert request to json
  res.json(await Person.findAll());
}) 

app.post('/persons', (req, res) => {
  res.send("Hallo Welt");
}) 

app.put('/persons/:id', (req, res) => {
  res.send("Hallo Welt");
}) 

app.delete('/persons/:id', (req, res) => {
  res.send("Hallo Welt");
}) 
