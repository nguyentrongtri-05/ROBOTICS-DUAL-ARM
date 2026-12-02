function onResetSample(app, ~, ~)
    if isBusy(app), return; end
    app.S.smp = app.S.smp([]);     % don moi phoi tren day chuyen, cap 1 phoi moi
    spawnSample(app);
    showStatus(app, '[SAMPLE SPAWN] Da cap phoi mau moi tai dau bang tai.', 'ok');
    updateAll(app);
end
