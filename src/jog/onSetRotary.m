function onSetRotary(app, val)
    if isnan(val), return; end
    if isBusy(app) || ~strcmp(app.S.mode, 'TEACH') || ~checkReady(app)
        if ~strcmp(app.S.mode, 'TEACH')
            showStatus(app, '[PLAY MODE] Chuyen sang TEACH de jog Truc A.', 'warn', false);
        end
        updateAll(app);
        return;
    end
    newAng = min(max(val, -180), 180);
    rotateTableTo(app, newAng);
    updateAll(app);
end
