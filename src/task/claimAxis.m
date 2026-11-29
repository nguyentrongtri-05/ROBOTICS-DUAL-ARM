function ok = claimAxis(app, ax)
% CLAIMAXIS  Danh dau truc (1 = R1, 2 = R2, 3 = EXTA) dang duoc task hien tai dieu khien.
%   Neu truc dang do task khac (job chinh / SUBn) dieu khien -> AL4004, tra ve false.
%   S.axisOwner(ax): -1 = tu do, 0 = job chinh, n = SUBn.
    me = app.S.curTask;
    owner = app.S.axisOwner(ax);
    if owner >= 0 && owner ~= me
        raiseAlarm(app, 4004, sprintf('%s dang do %s dieu khien - %s khong the di chuyen cung luc', ...
            axisName(ax), taskName(owner), taskName(me)));
        ok = false;
        return;
    end
    app.S.axisOwner(ax) = me;
    ok = true;
end

function s = axisName(ax)
    if ax == 3
        s = 'Truc A (EXTA)';
    else
        s = sprintf('R%d', ax);
    end
end
