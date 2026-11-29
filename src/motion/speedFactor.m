function f = speedFactor(app)
    if strcmp(app.S.mode, 'PLAY')
        f = app.S.ovrPct / 100;
    else
        fs = [0.10 0.25 0.50 1.00];
        f = fs(app.S.spdLevel);
    end
end
