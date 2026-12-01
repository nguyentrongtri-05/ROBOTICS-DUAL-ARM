function resetCellState(app)
    app.S.qDeg = app.S.homeDeg;
    app.S.rotaryAngleDeg = 0;
    app.S.pusher = struct('ext', 0, 'stall', false);
    app.S.out(:) = false;
    app.S.xout(:) = false;
    app.S.lamp(:) = false;
    app.S.inForce(:) = NaN;
    app.S.inForceX(:) = NaN;
    app.S.regI(:) = 0; app.S.regB(:) = 0; app.S.regR(:) = 0;
    oc = 3 - app.S.viewCab;   % bien cua tu kia
    if ~isempty(app.S.cabStore{oc})
        app.S.cabStore{oc}.regI(:) = 0;
        app.S.cabStore{oc}.regB(:) = 0;
        app.S.cabStore{oc}.regR(:) = 0;
        app.S.cabStore{oc}.cycleCount = 0;
        app.S.cabStore{oc}.cycleSimStart = [];
        app.S.cabStore{oc}.ctx = [];
        app.S.cabStore{oc}.stack = {};
    end
    resetRack(app);
    app.S.smp = app.S.smp([]);
    app.S.sampleNo = 0;
    app.S.scan = struct('done', false, 'ok', false);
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
    resetTasks(app, 'all');
    app.S.trail = {zeros(0, 3), zeros(0, 3)};
    refreshRegList(app, true);
end
