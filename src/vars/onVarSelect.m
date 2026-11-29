function onVarSelect(app, ~, ~)
    [name, val] = selectedVar(app);
    if isempty(name), return; end
    app.UI.edtVarVal.String = formatVals(val, '%.2f');
end
