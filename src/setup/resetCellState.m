function resetCellState(app)
    app.S.qDeg = app.S.homeDeg;
    app.S.rotaryAngleDeg = 0;
    app.S.out(:) = false;
    app.S.inForce(:) = NaN;
    app.S.regI(:) = 0; app.S.regB(:) = 0; app.S.regR(:) = 0;
    resetRack(app);
    app.S.sampleNo = 0;
    app.S.nextNG = false;
    app.S.binCount = 0;
    spawnSample(app);
    app.S.alarm = '';
    hideHitBox(app);
    app.S.shiftOn = false;
    app.S.cycleCount = 0;
    app.S.cycleSimStart = [];
    app.S.ctx = [];
    app.S.stack = {};
    app.S.trail = {zeros(0, 3), zeros(0, 3)};
    refreshRegList(app, true);
end
