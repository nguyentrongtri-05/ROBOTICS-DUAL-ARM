function onClearRec(app, ~, ~)
    app.S.rec.data = nan(10000, app.S.rec.nCols);
    app.S.rec.n = 0;
    showStatus(app, '[DATA] Da xoa du lieu ghi.', 'ok');
    updateAll(app);
end
