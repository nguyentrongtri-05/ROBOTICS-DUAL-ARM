function [qGoal, err, code] = targetToJoints(app, kind, val, rIdx, qSeed)
    qGoal = [];
    err = '';
    code = 0;
    switch kind
        case 'undef'
            err = ['Bien vi tri chua khai bao: ', val];
            code = 2003;
            return;
        case 'none'
            err = 'Lenh di chuyen thieu diem dich';
            code = 2001;
            return;
        case 'joint'
            if ~app.S.shiftOn
                lim = app.S.jointLimitsDeg;
                if any(val < lim(:, 1)' - 1e-6) || any(val > lim(:, 2)' + 1e-6)
                    err = 'Diem vuot gioi han mem cua khop';
                    code = 3002;
                    return;
                end
                qGoal = val;
                return;
            end
            [~, T] = fkR(app, rIdx, val);
        case 'pose'
            T = val;
    end
    if app.S.shiftOn
        T(1:3, 4) = T(1:3, 4) + app.S.shiftVec;
    end
    [qGoal, ok] = ikR(app, rIdx, T, qSeed);
    if ~ok
        T(1:3, 1:3) = rotx_3x3(pi);
        [qGoal, ok] = ikR(app, rIdx, T, qSeed);
    end
    if ~ok
        qGoal = [];
        err = sprintf('Diem (%.0f, %.0f, %.0f) mm ngoai tam voi cua R%d', T(1:3, 4) * 1000, rIdx);
        code = 3001;
    end
end
