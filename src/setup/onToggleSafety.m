function onToggleSafety(app, ~, ~)
    app.S.zoneEnable = logical(app.UI.chkZone2.Value);
    app.S.collEnable = logical(app.UI.chkColl.Value);
    app.S.envCollEnable = logical(app.UI.chkEnv.Value);
    showStatus(app, sprintf('[SAFETY] Vung giao thoa: %s | Va cham R1-R2: %s | Va cham moi truong: %s', ...
        onOff(app.S.zoneEnable), onOff(app.S.collEnable), onOff(app.S.envCollEnable)), 'ok');
    updateAll(app);
end
