function onResetSample(app, ~, ~)
    if isBusy(app), return; end
    app.S.smp = app.S.smp([]);     % don moi phoi tren day chuyen, cap 1 phoi moi
    spawnSample(app, 1);
    showStatus(app, '[SAMPLE SPAWN] Da cap phoi mau moi tai dau Bang tai 1.', 'ok');
    updateAll(app);
end
