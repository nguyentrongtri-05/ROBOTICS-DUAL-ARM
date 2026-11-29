function onTeachMove(app, type)
    if ~canEdit(app), return; end
    syncFromText(app);
    rIdx = app.S.activeRobot;
    vj = str2double(app.UI.edtVJ.String);
    if isnan(vj) || vj <= 0, vj = 50; end
    vj = min(vj, 100);
    v = str2double(app.UI.edtV.String);
    if isnan(v) || v <= 0, v = 150; end
    plStr = '';
    if app.UI.popPL.Value > 1
        plStr = [' PL=', app.UI.popPL.String{app.UI.popPL.Value}];
    end
    [robCtx, frameCtx] = contextAt(app, app.S.cursor);
    pushJobUndo(app);
    if strcmp(type, 'MOVLP')
        name = nextVarName(app, 'P');
        decl = sprintf('%s=%s', name, formatVals(currentPoseP(app, rIdx, frameCtx), '%.2f'));
        instr = sprintf('MOVL %s V=%.1f%s', name, v, plStr);
    else
        name = nextVarName(app, 'C');
        decl = sprintf('%s=%s', name, formatVals(app.S.qDeg(rIdx, :), '%.2f'));
        switch type
            case 'MOVJ', instr = sprintf('MOVJ %s VJ=%.2f%s', name, vj, plStr);
            case 'MOVL', instr = sprintf('MOVL %s V=%.1f%s', name, v, plStr);
            otherwise,   instr = sprintf('MOVC %s V=%.1f%s', name, v, plStr);
        end
    end
    insertPosDeclRaw(app, decl);
    newL = {instr};
    if robCtx ~= rIdx
        newL = [{sprintf('SETROBOT %d', rIdx)}; newL];
    end
    doInsertLines(app, newL);
    showStatus(app, sprintf('[TEACH] R%d: %s  (%s)', rIdx, instr, decl), 'ok');
end
