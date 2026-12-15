const zaehle_bis = (n, callback) =>{
    for(i=0; i< n ;i++){
        console.log(i)
        if(i%2 ==1){
            console.log(i);
        }else{
            console.log(callback(i));
        }
    }
}

zaehle_bis(6, (zahl) => zahl * 100)   // → 0 100 2 300 4 500
zaehle_bis(6, (zahl) => 0)   