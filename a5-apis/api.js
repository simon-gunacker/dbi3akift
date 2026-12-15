const express = require('express')

const app = express()

app.listen(3000, '127.0.0.1', error => {
  // Der erste Error ist der Funktions name
  console.error(error);
  process.exitCode = 1;
})

app.get('/') 
