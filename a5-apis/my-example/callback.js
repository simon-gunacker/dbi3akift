

const zaehle_bis = (n, callback) => {
    for (i = 1; i <= n; i++) {
        if (i % 2 == 0)
            console.log(i);
        else
            console.log(callback(i));
    }
};

zaehle_bis(20, () => {
    return 'ok';
});

zaehle_bis(5, i => i * 10);
