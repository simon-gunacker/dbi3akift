const express = require('express')
const {Person}= require('./orm')
const app =express()
app.use(express.json())

app.get('/',(req,res)=>{
    res.send('hallo welt');
})

app.get('/persons',async (req,res)=>{
    res.json( await Personen.findall());
})
app.post('/persons', async (req, res) => {
    res.json(await Personen.create(req.body));
})

app.put('/persons/:id', async (req, res) => {
    res.json(await Personen.update(req.body, { where: { id: req.params.id } }));
})

app.delete('/persons/:id', async (req, res) => {
    res.json(await Personen.destroy({ where: { id: req.params.id } }));
})



app.listen(3000, '127.0.0.1',error=>{
    console.error(error);
    process.exitCode=1;
})