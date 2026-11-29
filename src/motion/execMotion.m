function [res, nextPc] = execMotion(app, u, pc, prog, allowArc)
    res = 'next';
    nextPc = pc + 1;
    mtype = regexp(u, '^\w+', 'match', 'once');
    rIdx = app.S.activeRobot;
    qCur = app.S.qDeg(rIdx, :);
    arcMid = [];
    if strcmp(mtype, 'IMOV')
        [~, T_cur] = fkR(app, rIdx, qCur);
        T_goal = imovTarget(app, u, app.S.runFrame, T_cur, prog);
        [qGoal, ok] = ikR(app, rIdx, T_goal, qCur);
        if ~ok
            raiseAlarm(app, 3001, sprintf('IMOV ngoai tam voi (dong %04d)', pc - 1));
            res = 'alarm';
            return;
        end
        linType = 'MOVL';
    else
        [kind, val] = parseMotionTarget(app, u, rIdx, app.S.runFrame, prog);
        [qGoal, err, code] = targetToJoints(app, kind, val, rIdx, qCur);
        if ~isempty(err)
            raiseAlarm(app, code, sprintf('%s (dong %04d)', err, pc - 1));
            res = 'alarm';
            return;
        end
        linType = mtype;
        if strcmp(mtype, 'MOVC')
            linType = 'MOVL';
            if allowArc
                k2 = pc + 1;
                while k2 <= numel(prog.lines) && isNoopLine(prog.lines{k2})
                    k2 = k2 + 1;
                end
                if k2 <= numel(prog.lines) && startsWith(upper(prog.lines{k2}), 'MOVC')
                    u2 = upper(prog.lines{k2});
                    [kind2, val2] = parseMotionTarget(app, u2, rIdx, app.S.runFrame, prog);
                    [qEnd, err2] = targetToJoints(app, kind2, val2, rIdx, qGoal);
                    if isempty(err2)
                        [~, Tmid] = fkR(app, rIdx, qGoal);
                        arcMid = Tmid(1:3, 4);
                        qGoal = qEnd;
                        u = u2;
                        nextPc = k2 + 1;
                        linType = 'MOVC';
                    end
                end
            end
        end
    end
    untilCond = '';
    tokU = regexp(u, '\sUNTIL\s+((?:IN|OT)#\(\d+\)\s*=\s*(?:ON|OFF))', 'tokens', 'once');
    if ~isempty(tokU)
        untilCond = tokU{1};
    end
    T = motionDuration(app, linType, u, qCur, qGoal, rIdx, arcMid);
    res = moveRobot(app, rIdx, qGoal, linType, T, arcMid, untilCond);
    if strcmp(res, 'hold')
        nextPc = pc;
    end
end
