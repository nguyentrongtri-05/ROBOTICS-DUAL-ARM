function [res, nextPc, didWork] = execInstr(app, lin, pc, prog)
    res = 'next';
    nextPc = pc + 1;
    didWork = true;
    u = upper(strtrim(lin));
    if isempty(u) || startsWith(u, '''') || startsWith(u, '//') || strcmp(u, 'NOP') || startsWith(u, '*')
        didWork = false;
        return;
    end
    if strcmp(u, 'END')
        res = 'end';
        return;
    end

    % --- Lenh dieu khien luong co the kem IF ---
    if ~isempty(regexp(u, '^(JUMP|CALL|RET|PAUSE)\>', 'once'))
        body = u;
        condOk = true;
        tokIf = regexp(u, '^(.*?)\s+IF\s+(.+)$', 'tokens', 'once');
        if ~isempty(tokIf)
            body = strtrim(tokIf{1});
            [condOk, valid] = evalCond(app, tokIf{2});
            if ~valid
                raiseAlarm(app, 2001, sprintf('Dieu kien IF sai cu phap (dong %04d): %s', pc - 1, tokIf{2}));
                res = 'alarm';
                return;
            end
        end
        if strcmp(body, 'RET')
            if condOk, res = 'end'; end
            return;
        end
        if strcmp(body, 'PAUSE')
            if condOk
                res = 'pause';
                showStatus(app, sprintf('[PAUSE] Dung tai dong %04d - nhan START / FWD de tiep tuc.', pc - 1), 'warn');
            end
            return;
        end
        tok = regexp(body, '^JUMP\s+(\*\w+)$', 'tokens', 'once');
        if ~isempty(tok)
            if condOk
                if isKey(prog.labels, tok{1})
                    nextPc = prog.labels(tok{1});
                else
                    raiseAlarm(app, 2002, sprintf('Khong tim thay nhan %s (dong %04d)', tok{1}, pc - 1));
                    res = 'alarm';
                end
            end
            return;
        end
        tok = regexp(body, '^CALL\s+JOB:(\w+)$', 'tokens', 'once');
        if ~isempty(tok)
            if condOk
                if numel(app.S.stack) >= 8
                    raiseAlarm(app, 5001, 'CALL JOB long nhau qua 8 cap');
                    res = 'alarm';
                    return;
                end
                subLines = loadSubJobLines(app, tok{1});
                if isempty(subLines)
                    raiseAlarm(app, 2004, sprintf('Khong tim thay JOB:%s (%s.JBI)', tok{1}, tok{1}));
                    res = 'alarm';
                    return;
                end
                sub = compileJob(subLines);
                if isempty(sub.name), sub.name = tok{1}; end
                kP = keys(sub.posP);
                for k = 1:numel(kP)
                    app.S.posVarsP(kP{k}) = sub.posP(kP{k});
                end
                app.S.pendingCall = sub;
                res = 'call';
                showStatus(app, ['[CALL] Goi job con JOB:', sub.name], 'ok');
            end
            return;
        end
        raiseAlarm(app, 2001, sprintf('Lenh khong hop le (dong %04d): %s - %s', pc - 1, lin, syntaxHint(u)));
        res = 'alarm';
        return;
    end

    % --- Da nhiem: PSTART / PWAIT ---
    tok = regexp(u, '^PSTART\s+JOB:(\w+)\s+SUB([12])$', 'tokens', 'once');
    if ~isempty(tok)
        if app.S.curTask > 10
            raiseAlarm(app, 2006, sprintf('PSTART: mo phong chi ho tro da nhiem o TU 1 (dong %04d, %s)', pc - 1, taskName(app.S.curTask)));
            res = 'alarm';
        elseif app.S.curTask > 0
            raiseAlarm(app, 2006, sprintf('PSTART chi dung trong job chinh (dong %04d cua %s)', pc - 1, taskName(app.S.curTask)));
            res = 'alarm';
        elseif ~strcmp(app.S.mode, 'PLAY')
            showStatus(app, sprintf('[PSTART] TEACH/FWD khong chay task con - bo qua JOB:%s (chay o PLAY).', tok{1}), 'warn');
        else
            res = startSubTask(app, tok{1}, str2double(tok{2}), pc);
        end
        return;
    end
    tok = regexp(u, '^PWAIT\s+SUB([12])$', 'tokens', 'once');
    if ~isempty(tok)
        if app.S.curTask > 0
            raiseAlarm(app, 2006, sprintf('PWAIT chi dung trong job chinh (dong %04d cua %s)', pc - 1, taskName(app.S.curTask)));
            res = 'alarm';
        else
            res = waitSubTasks(app, str2double(tok{1}));
        end
        return;
    end

    % --- Chon robot / he toa do ---
    tok = regexp(u, '^(?:SETROBOT|ROBOT)\s+(\d+)$', 'tokens', 'once');
    if ~isempty(tok)
        r = str2double(tok{1});
        if r == app.S.curCab
            app.S.activeRobot = r;
            updateAll(app);
        elseif r == 1 || r == 2
            % Moi robot co tu dieu khien (YRC1000micro) rieng: job tren tu nay khong dieu khien duoc robot kia
            raiseAlarm(app, 2008, sprintf('SETROBOT %d: TU %d chi dieu khien %s - R%d thuoc TU %d, viet job rieng cho tu do (dong %04d)', ...
                r, app.S.curCab, cabRobotText(app.S.curCab), r, r, pc - 1));
            res = 'alarm';
        else
            raiseAlarm(app, 2001, sprintf('Robot R%d khong ton tai (dong %04d)', r, pc - 1));
            res = 'alarm';
        end
        return;
    end
    if startsWith(u, 'UF#(1)') || startsWith(u, 'FRAME USER')
        app.S.runFrame = 'USER1';
        app.S.coordMode = 'USER1';
        updateCoordButtons(app);
        updateAll(app);
        return;
    end
    if startsWith(u, 'UF#(0)') || startsWith(u, 'FRAME WORLD') || startsWith(u, 'FRAME BASE')
        app.S.runFrame = 'WORLD';
        app.S.coordMode = 'WORLD';
        updateCoordButtons(app);
        updateAll(app);
        return;
    end

    % --- Thoi gian / I/O ---
    tok = regexp(u, '^TIMER\s+T\s*=\s*([\d\.]+)$', 'tokens', 'once');
    if ~isempty(tok)
        if app.S.noBlock
            app.S.pendingOp = struct('type', 'timer', 't0', app.S.simTime, 'T', str2double(tok{1}), 'offOut', 0);
            res = 'op';
        elseif ~waitSeconds(app, str2double(tok{1}))
            res = 'hold';
        end
        return;
    end
    tok = regexp(u, '^DOUT\s+OT#\((\d+)\)\s+(ON|OFF)$', 'tokens', 'once');
    if ~isempty(tok)
        n = str2double(tok{1});
        if n < 1 || n > 10
            raiseAlarm(app, 2001, sprintf('OT#(%d) ngoai pham vi 1..10', n));
            res = 'alarm';
            return;
        end
        if ~ioWiredOrAlarm(app, 'OT', n, pc), res = 'alarm'; return; end
        setOutput(app, n, strcmp(tok{2}, 'ON'));
        return;
    end
    tok = regexp(u, '^PULSE\s+OT#\((\d+)\)', 'tokens', 'once');
    if ~isempty(tok)
        n = str2double(tok{1});
        tP = parseNumParam(u, 'T', 0.3);
        if ~ioWiredOrAlarm(app, 'OT', n, pc), res = 'alarm'; return; end
        setOutput(app, n, true);
        if app.S.noBlock
            app.S.pendingOp = struct('type', 'timer', 't0', app.S.simTime, 'T', tP, 'offOut', n);
            res = 'op';
            return;
        end
        waitSeconds(app, tP);
        setOutput(app, n, false);
        return;
    end
    if startsWith(u, 'WAIT ')
        % Luu y: regexp cua MATLAB bo token nam trong nhom tuy chon (?:..(..))?
        % nen tach rieng tham so T= (timeout) o cuoi dong.
        condStr = strtrim(u(6:end));
        tStr = '';
        tokT = regexp(condStr, '\s+T\s*=\s*([\d\.]+)\s*$', 'tokens', 'once');
        if ~isempty(tokT)
            tStr = tokT{1};
            condStr = strtrim(regexprep(condStr, '\s+T\s*=\s*[\d\.]+\s*$', ''));
        end
        res = execWait(app, condStr, tStr, pc);
        return;
    end
    tok = regexp(u, '^DIN\s+(B\d+)\s+IN#\((\d+)\)$', 'tokens', 'once');
    if ~isempty(tok)
        if ~ioWiredOrAlarm(app, 'IN', str2double(tok{2}), pc), res = 'alarm'; return; end
        setVar(app, tok{1}, double(getInput(app, str2double(tok{2}))));
        refreshRegList(app, false);
        return;
    end
    if startsWith(u, 'MSG')
        msg = strtrim(strrep(strtrim(lin(4:end)), '"', ''));
        showStatus(app, ['[MSG] ', msg], 'ok');
        logEvent(app, ['MSG: ', msg]);
        return;
    end

    % --- Thanh ghi ---
    tok = regexp(u, '^(SET|ADD|SUB|MUL|DIV)\s+([IBR]\d+)\s+(\S+)$', 'tokens', 'once');
    if ~isempty(tok)
        a = getVar(app, tok{2});
        b = getOperand(app, tok{3});
        if isnan(a) || isnan(b)
            raiseAlarm(app, 2001, sprintf('Toan hang sai (dong %04d): %s', pc - 1, lin));
            res = 'alarm';
            return;
        end
        switch tok{1}
            case 'SET', v = b;
            case 'ADD', v = a + b;
            case 'SUB', v = a - b;
            case 'MUL', v = a * b;
            case 'DIV'
                if b == 0
                    raiseAlarm(app, 2005, sprintf('Chia cho 0 (dong %04d)', pc - 1));
                    res = 'alarm';
                    return;
                end
                v = a / b;
                if tok{2}(1) ~= 'R', v = fix(v); end
        end
        setVar(app, tok{2}, v);
        refreshRegList(app, false);
        updateAll(app);
        return;
    end
    tok = regexp(u, '^(INC|DEC)\s+([IBR]\d+)$', 'tokens', 'once');
    if ~isempty(tok)
        a = getVar(app, tok{2});
        if isnan(a)
            raiseAlarm(app, 2001, sprintf('Bien sai (dong %04d): %s', pc - 1, lin));
            res = 'alarm';
            return;
        end
        if strcmp(tok{1}, 'INC'), setVar(app, tok{2}, a + 1); else, setVar(app, tok{2}, a - 1); end
        refreshRegList(app, false);
        updateAll(app);
        return;
    end

    % --- Phan tu bien vi tri P: SETE / GETE ---
    tok = regexp(u, '^SETE\s+(P\d+)\s*\(\s*([1-6])\s*\)\s+(\S+)$', 'tokens', 'once');
    if ~isempty(tok)
        v = getOperand(app, tok{3});
        if isnan(v)
            raiseAlarm(app, 2001, sprintf('SETE: gia tri sai (dong %04d)', pc - 1));
            res = 'alarm';
            return;
        end
        vals = zeros(1, 6);
        if isKey(prog.posP, tok{1})
            vals = prog.posP(tok{1});
        elseif isKey(app.S.posVarsP, tok{1})
            vals = app.S.posVarsP(tok{1});
        end
        vals(str2double(tok{2})) = v;
        prog.posP(tok{1}) = vals;
        app.S.posVarsP(tok{1}) = vals;
        return;
    end
    tok = regexp(u, '^GETE\s+([IBR]\d+)\s+(P\d+)\s*\(\s*([1-6])\s*\)$', 'tokens', 'once');
    if ~isempty(tok)
        if isKey(prog.posP, tok{2})
            vals = prog.posP(tok{2});
        elseif isKey(app.S.posVarsP, tok{2})
            vals = app.S.posVarsP(tok{2});
        else
            raiseAlarm(app, 2003, sprintf('GETE: bien %s chua khai bao (dong %04d)', tok{2}, pc - 1));
            res = 'alarm';
            return;
        end
        setVar(app, tok{1}, vals(str2double(tok{3})));
        refreshRegList(app, false);
        return;
    end

    % --- Dich song song ---
    if strcmp(u, 'SFTOFF')
        app.S.shiftOn = false;
        return;
    end
    if startsWith(u, 'SFTON')
        [vec, okS] = getShiftVector(app, u, prog);
        if ~okS
            raiseAlarm(app, 2003, sprintf('SFTON: bien P chua khai bao (dong %04d)', pc - 1));
            res = 'alarm';
            return;
        end
        app.S.shiftOn = true;
        app.S.shiftVec = vec;
        showStatus(app, sprintf('[SFTON] Dich (%.1f, %.1f, %.1f) mm', vec * 1000), 'ok');
        return;
    end

    % --- Truc ngoai EXTA ---
    tok = regexp(u, '^(?:MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A\s*)\s*([-\d\.]+)', 'tokens', 'once');
    if ~isempty(tok)
        if app.S.curCab ~= 1
            raiseAlarm(app, 2008, sprintf('EXTA: Truc A la truc ngoai cua TU 1 - TU %d khong dieu khien duoc (dong %04d)', app.S.curCab, pc - 1));
            res = 'alarm';
            return;
        end
        res = animateRotary(app, str2double(tok{1}), parseNumParam(u, 'VJ', 50));
        return;
    end

    % --- Lenh di chuyen ---
    if ~isempty(regexp(u, '^(MOVJ|MOVL|MOVC|IMOV)(\s|$)', 'once'))
        [res, nextPc] = execMotion(app, u, pc, prog, true);
        return;
    end

    raiseAlarm(app, 2001, sprintf('Lenh khong hop le (dong %04d): %s - %s', pc - 1, lin, syntaxHint(u)));
    res = 'alarm';
end

function ok = ioWiredOrAlarm(app, kind, n, pc)
    % Moi tu chi dung duoc I/O noi vao tu do (ioWired) - dung I/O cua tu kia -> AL2007
    ok = ioWired(kind, n, app.S.curCab);
    if ~ok
        raiseAlarm(app, 2007, sprintf('%s#(%d) khong noi voi TU %d (thuoc TU %d) - dung tin hieu lien dong OT#9/10 -> IN#10/11 (dong %04d)', ...
            kind, n, app.S.curCab, 3 - app.S.curCab, pc - 1));
    end
end
