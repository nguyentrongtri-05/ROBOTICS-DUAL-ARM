function setCursor(app, i)
    if app.S.running, return; end
    n = numel(app.S.prog.lines);
    app.S.cursor = min(max(round(i), 1), max(n, 1));
    app.UI.lstJob.Value = app.S.cursor;
    app.S.ctx = [];
    app.S.stack = {};
    resetTasks(app);
    app.S.cycleSimStart = [];
    updateLineEditFromCursor(app);
    updateExecLabel(app, 'CURSOR');
end
