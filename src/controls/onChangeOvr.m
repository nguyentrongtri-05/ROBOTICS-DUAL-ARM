function onChangeOvr(app, src, ~)
    vals = [10 25 50 75 100];
    app.S.ovrPct = vals(src.Value);
    showStatus(app, sprintf('[OVERRIDE] Toc do PLAY = %d%% toc do lap trinh.', app.S.ovrPct), 'ok');
    updateAll(app);
end
