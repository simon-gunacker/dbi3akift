const zaehlen_bis = (n, callback) => {
  for (i = 0; i < n; i++) {
    if (i % 2 == 0) {
      console.log(i);
    }
    else {
      console.log(callback(i));
    }
  }
}

zaehlen_bis(20, i => i * 100);
zaehlen_bis(20, i => i * 0);
