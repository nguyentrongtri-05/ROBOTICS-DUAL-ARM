function onNewVar(app, prefix)
    if ~canEdit(app), return; end
    syncFromText(app);
    rIdx = app.S.activeRobot;
    pushJobUndo(app);
    name = nextVarName(app, prefix);
    if prefix == 'C'
        decl = sprintf('%s=%s', name, formatVals(app.S.qDeg(rIdx, :), '%.2f'));
    else
        decl = sprintf('%s=%s', name, formatVals(currentPoseP(app, rIdx, 'WORLD'), '%.2f'));
    end
    insertPosDeclRaw(app, decl);
    refreshJobList(app);
    k = find(strcmp(app.S.varKeys, name), 1);
    if ~isempty(k)
        app.UI.lstVars.Value = k;
        onVarSelect(app, [], []);
    end
    showStatus(app, ['[BIEN] Da tao bien moi: ', decl], 'ok');
end
