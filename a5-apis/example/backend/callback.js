const count_to = (n, callback) => {
    for (i=0; i<n; i++) {
        console.log(i);
        if (i % 2 == 0) {
            console.log(i);
        } else {
            console.log(callback(i));
        }
    }
}

count_to(100, i => i*100);
count_to(100, i => 0);