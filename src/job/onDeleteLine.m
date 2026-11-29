function onDeleteLine(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    n = numel(app.S.prog.lines);
    if n == 0, return; end
    c = app.S.cursor;
    if any(strcmpi(app.S.prog.lines{c}, {'NOP', 'END'}))
        showStatus(app, '[EDIT] Khong xoa duoc dong NOP / END.', 'warn', false);
        return;
    end
    pushJobUndo(app);
    removed = app.S.prog.lines{c};
    app.S.jobLines(app.S.prog.rawIdx(c)) = [];
    refreshJobList(app);
    setCursor(app, min(c, numel(app.S.prog.lines)));
    showStatus(app, ['[EDIT] Da xoa: ', removed], 'ok');
end
