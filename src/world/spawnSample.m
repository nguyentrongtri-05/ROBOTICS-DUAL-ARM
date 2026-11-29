function spawnSample(app)
    app.S.samplePos = [0.22, -0.32, 0.021];
    app.S.sampleState = 'conv1';
    app.S.sampleNo = app.S.sampleNo + 1;
    app.S.sampleGood = ~app.S.nextNG && mod(app.S.sampleNo, app.S.ngEvery) ~= 0;
    app.S.nextNG = false;
    app.S.scan.done = false;
    app.S.scan.ok = false;
end
