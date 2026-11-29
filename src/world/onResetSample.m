function onResetSample(app, ~, ~)
    if isBusy(app), return; end
    spawnSample(app);
    showStatus(app, '[SAMPLE SPAWN] Da cap phoi mau moi tai dau Bang tai 1.', 'ok');
    updateAll(app);
end
