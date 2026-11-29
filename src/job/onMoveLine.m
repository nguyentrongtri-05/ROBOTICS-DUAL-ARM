function onMoveLine(app, dirSign)
    if ~canEdit(app), return; end
    syncFromText(app);
    n = numel(app.S.prog.lines);
    c = app.S.cursor;
    c2 = c + dirSign;
    if n == 0 || c2 < 1 || c2 > n, return; end
    if any(strcmpi(app.S.prog.lines{c}, {'NOP', 'END'})) || any(strcmpi(app.S.prog.lines{c2}, {'NOP', 'END'}))
        showStatus(app, '[EDIT] Khong di chuyen qua dong NOP / END.', 'warn', false);
        return;
    end
    pushJobUndo(app);
    a = app.S.prog.rawIdx(c);
    b = app.S.prog.rawIdx(c2);
    tmp = app.S.jobLines{a};
    app.S.jobLines{a} = app.S.jobLines{b};
    app.S.jobLines{b} = tmp;
    refreshJobList(app);
    setCursor(app, c2);
end
