function ok = insertInstrLines(app, newLines)
    ok = false;
    if ~canEdit(app), return; end
    syncFromText(app);
    pushJobUndo(app);
    doInsertLines(app, newLines);
    ok = true;
end
