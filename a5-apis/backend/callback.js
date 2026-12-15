// default parameters callback = i=>i returns i
const count_til = (n=1, callback=i=>i) => { // same as: function count_til(n) {}
    for (i = 0; i < n; i++) {
        if (i % 2 == 0) {
            console.log(i);
        } else {
            console.log(callback(i));
        }
    }
}

count_til(20, i => i * 100);
// count_til(20, i => i = 0);