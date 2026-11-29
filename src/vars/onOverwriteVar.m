function onOverwriteVar(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    [name, ~] = selectedVar(app);
    if isempty(name) || ~isKey(app.S.prog.posRaw, name), return; end
    rIdx = app.S.activeRobot;
    pushJobUndo(app);
    if name(1) == 'C'
        app.S.jobLines{app.S.prog.posRaw(name)} = sprintf('%s=%s', name, formatVals(app.S.qDeg(rIdx, :), '%.2f'));
    else
        app.S.jobLines{app.S.prog.posRaw(name)} = sprintf('%s=%s', name, formatVals(currentPoseP(app, rIdx, 'WORLD'), '%.2f'));
    end
    sel = app.UI.lstVars.Value;
    refreshJobList(app);
    app.UI.lstVars.Value = min(sel, numel(app.UI.lstVars.String));
    onVarSelect(app, [], []);
    showStatus(app, sprintf('[BIEN] Da ghi de %s = tu the hien tai cua R%d.', name, rIdx), 'ok');
end
