function onModifyPos(app, ~, ~)
    if ~canEdit(app), return; end
    syncFromText(app);
    if isempty(app.S.prog.lines), return; end
    c = app.S.cursor;
    lin = app.S.prog.lines{c};
    u = upper(lin);
    if isempty(regexp(u, '^(MOVJ|MOVL|MOVC)\s', 'once')) || contains(u, 'EXTA')
        showStatus(app, '[MODIFY] Dua con tro toi lenh MOVJ / MOVL / MOVC can sua diem.', 'warn', false);
        return;
    end
    [robCtx, frameCtx] = contextAt(app, c);
    rIdx = app.S.activeRobot;
    if robCtx ~= rIdx
        showStatus(app, sprintf('[MODIFY] Dong nay thuoc R%d - hay chon ROBOT %d.', robCtx, robCtx), 'warn', false);
        return;
    end
    frameUse = frameCtx;
    if contains(u, 'UF#(1)'), frameUse = 'USER1'; end
    tokC = regexp(u, '\<(C\d+)\>', 'tokens', 'once');
    tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
    pushJobUndo(app);
    if ~isempty(tokC) && isKey(app.S.prog.posRaw, tokC{1})
        app.S.jobLines{app.S.prog.posRaw(tokC{1})} = sprintf('%s=%s', tokC{1}, formatVals(app.S.qDeg(rIdx, :), '%.2f'));
        what = tokC{1};
    elseif ~isempty(tokP) && isKey(app.S.prog.posRaw, tokP{1})
        app.S.jobLines{app.S.prog.posRaw(tokP{1})} = sprintf('%s=%s', tokP{1}, formatVals(currentPoseP(app, rIdx, frameUse), '%.2f'));
        what = tokP{1};
    elseif ~isempty(regexp(u, '\<[XYZ]\s*=', 'once'))
        pv = currentPoseP(app, rIdx, frameUse);
        keysXYZ = {'X', 'Y', 'Z', 'RX', 'RY', 'RZ'};
        newLine = lin;
        for k = 1:6
            newLine = setNumParam(newLine, keysXYZ{k}, pv(k));
        end
        app.S.jobLines{app.S.prog.rawIdx(c)} = newLine;
        what = 'X/Y/Z';
    elseif ~isempty(regexp(u, '\<J1\s*=', 'once'))
        newLine = lin;
        for k = 1:6
            newLine = setNumParam(newLine, sprintf('J%d', k), app.S.qDeg(rIdx, k));
        end
        app.S.jobLines{app.S.prog.rawIdx(c)} = newLine;
        what = 'J1..J6';
    else
        name = nextVarName(app, 'C');
        rawLine = app.S.prog.rawIdx(c);
        newLine = regexprep(lin, '^(\S+)', ['$1 ', name], 'once');
        app.S.jobLines{rawLine} = newLine;
        insertPosDeclRaw(app, sprintf('%s=%s', name, formatVals(app.S.qDeg(rIdx, :), '%.2f')));
        what = name;
    end
    refreshJobList(app);
    setCursor(app, c);
    showStatus(app, sprintf('[MODIFY POS] Dong %04d: da ghi de %s bang tu the hien tai cua R%d.', c - 1, what, rIdx), 'ok');
end
