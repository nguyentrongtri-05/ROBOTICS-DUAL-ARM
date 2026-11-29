function onModifyLine(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    txt = strtrim(app.UI.edtLine.String);
    n = numel(app.S.prog.lines);
    if n == 0 || isempty(txt), return; end
    old = app.S.prog.lines{app.S.cursor};
    if any(strcmpi(old, {'NOP', 'END'}))
        showStatus(app, '[EDIT] Khong sua dong NOP / END.', 'warn', false);
        return;
    end
    pushJobUndo(app);
    c = app.S.cursor;
    app.S.jobLines{app.S.prog.rawIdx(c)} = txt;
    app.S.lineEditAuto = txt;
    refreshJobList(app);
    setCursor(app, c);
    err = validateInstr(upper(txt));
    if isempty(err)
        showStatus(app, sprintf('[EDIT] Dong %04d: %s', c - 1, txt), 'ok');
    else
        showStatus(app, sprintf('[EDIT] Dong %04d (CANH BAO: %s)', c - 1, err), 'warn', false);
    end
end
