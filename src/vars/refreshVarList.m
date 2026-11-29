function refreshVarList(app)
    kC = sort(keys(app.S.prog.posC));
    kP = sort(keys(app.S.prog.posP));
    items = {};
    app.S.varKeys = {};
    for k = 1:numel(kC)
        items{end+1} = sprintf('%-7s J:%s', kC{k}, sprintf('%7.1f', app.S.prog.posC(kC{k}))); %#ok<AGROW>
        app.S.varKeys{end+1} = kC{k};
    end
    for k = 1:numel(kP)
        items{end+1} = sprintf('%-7s P:%s', kP{k}, sprintf('%7.1f', app.S.prog.posP(kP{k}))); %#ok<AGROW>
        app.S.varKeys{end+1} = kP{k};
    end
    if isempty(items)
        items = {'(Job chua co bien vi tri)'};
    end
    app.UI.lstVars.String = items;
    app.UI.lstVars.Value = min(max(app.UI.lstVars.Value, 1), numel(items));
end
