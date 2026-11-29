function onEditVarValue(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    [name, ~] = selectedVar(app);
    if isempty(name) || ~isKey(app.S.prog.posRaw, name), return; end
    vals = sscanf(strrep(app.UI.edtVarVal.String, ',', ' '), '%f')';
    if (name(1) == 'C' && numel(vals) ~= 6) || (name(1) == 'P' && ~any(numel(vals) == [3 6]))
        showStatus(app, '[BIEN] Can 6 gia tri (C) hoac 3/6 gia tri (P), cach nhau dau phay.', 'warn', false);
        return;
    end
    pushJobUndo(app);
    app.S.jobLines{app.S.prog.posRaw(name)} = sprintf('%s=%s', name, formatVals(vals, '%.2f'));
    sel = app.UI.lstVars.Value;
    refreshJobList(app);
    app.UI.lstVars.Value = min(sel, numel(app.UI.lstVars.String));
    showStatus(app, sprintf('[BIEN] %s = %s', name, formatVals(vals, '%.2f')), 'ok');
end
