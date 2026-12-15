const {Sequelize} =require ('sequelize');
const initModels = require('./models/init-models');
const personen = require('./models/personen');

// erbindung zu db
const sequelize= new Sequelize({
    storage :'personen.db',
    dialect:'sqlite',
});


// MODELS 'registriren'
const {personen:Personen }=initModels(sequelize);

module.exports={sequelize,Personen}


async function main(){

     await Personen.create({first: 'Max', last: 'Mustermann'})
     console.log(await Personen.findAll({raw:true}));

}

if( require.main=== module){
    main()
    .finally(()=>sequelize.close())
    .catch(error=>{
        console.error(error);
        process.exitCode =-1;
    });
}