const express = require('express')
const { Person } = require('./orm')

const app = express()

app.use(express.json())

const server = app.listen(3000, '127.0.0.1');

server.on('error', err => {
  // Der erste Error ist der Funktions name
  console.error(err);
  process.exit(1);
});

server.on('listening', () => {
  console.log('Server läuft auf http://127.0.0.1:3000');
});

// Die Callback Function muss wissen was sie bruacht und was sie ausgibt, wenn ich es schreibe
app.get('/', (req, res) => {
  res.send("Hallo Welt");
}) 

app.get('/persons', async (req, res) => {
  // convert request to json
  res.json(await Person.findAll());
}) 

app.post('/persons', async (req, res) => {
  const person = await Person.create(req.body);
  res.json(person);
});

app.put('/persons/:id', async (req, res) => {
  await Person.update(req.body,
    { where: {
      id: req.params.id } });
  const person = await Person.findByPk(req.params.id);
  res.json(person);
}) 

app.delete('/persons/:id', async (req, res) => {
  await Person.destroy({ where: {
    id: req.params.id } });
  res.json({ ok: true });
});
