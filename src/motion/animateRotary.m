function res = animateRotary(app, angGoal, vj)
    res = 'next';
    angGoal = min(max(angGoal, -180), 180);
    a0 = app.S.rotaryAngleDeg;
    vj = min(max(vj, 1), 100);
    T = max(abs(angGoal - a0) / (360 * vj / 100) / speedFactor(app), 0.15);
    nSteps = max(1, ceil(T / app.S.simDt - 1e-9));
    paceStart(app);
    for k = 1:nSteps
        if ~motionOk(app)
            res = 'hold';
            updateAll(app);
            return;
        end
        uu = 0.5 * (1 - cos(pi * k / nSteps));
        rotateTableTo(app, a0 + uu * (angGoal - a0));
        simTick(app);
    end
    updateAll(app);
end
