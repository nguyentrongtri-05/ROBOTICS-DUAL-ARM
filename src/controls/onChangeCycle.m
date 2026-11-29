function onChangeCycle(app, src, ~)
    modes = {'STEP', '1CYCLE', 'AUTO'};
    app.S.cycleMode = modes{src.Value};
    showStatus(app, ['[CHU KY] Che do chay: ', app.S.cycleMode], 'ok');
    updateAll(app);
end
