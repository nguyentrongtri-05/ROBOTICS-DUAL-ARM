function onSetRegister(app, ~, ~)
    tok = regexp(upper(strtrim(app.UI.edtReg.String)), '^([IBR]\d+)\s*=\s*(-?[\d\.]+)$', 'tokens', 'once');
    if isempty(tok)
        showStatus(app, '[REG] Cu phap: I001=5 / B000=1 / R002=1.5', 'warn', false);
        return;
    end
    if ~setVar(app, tok{1}, str2double(tok{2}))
        showStatus(app, '[REG] Chi so thanh ghi 000..099.', 'warn', false);
        return;
    end
    refreshRegList(app, true);
    showStatus(app, sprintf('[REG] %s = %s', tok{1}, tok{2}), 'ok');
    updateAll(app);
end
