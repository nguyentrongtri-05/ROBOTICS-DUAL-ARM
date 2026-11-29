function onResetCell(app, ~, ~)
    if isBusy(app)
        showStatus(app, '[RESET CELL] Nhan HOLD truoc.', 'warn', false);
        return;
    end
    resetCellState(app);
    showStatus(app, '[RESET CELL] Robot ve Home, xoa I/O, bien, phoi va khay.', 'ok');
    logEvent(app, 'Reset toan bo cell.');
    updateAll(app);
end
