function onInsertLine(app, ~, ~)
    txt = strtrim(app.UI.edtLine.String);
    if isempty(txt)
        showStatus(app, '[EDIT] Nhap lenh vao o soan lenh truoc (hoac chon mau lenh).', 'warn', false);
        return;
    end
    err = validateInstr(upper(txt));
    if insertInstrLines(app, {txt})
        app.S.lineEditAuto = txt;
        if isempty(err)
            showStatus(app, ['[EDIT] Da chen: ', txt], 'ok');
        else
            showStatus(app, ['[EDIT] Da chen (CANH BAO: ', err, '): ', txt], 'warn', false);
        end
    end
end
