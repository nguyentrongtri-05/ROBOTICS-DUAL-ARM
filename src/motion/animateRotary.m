function res = animateRotary(app, angGoal, vj)
% ANIMATEROTARY  Quay ban xoay Truc A (EXTA) toi goc tuyet doi.
%   Task con PSTART (S.noBlock): chi tao lenh cho -> res = 'op'.
    res = 'next';
    op = rotaryOpInit(app, angGoal, vj);
    if app.S.noBlock
        app.S.pendingOp = op;
        res = 'op';
        return;
    end
    if ~claimAxis(app, 3)
        res = 'alarm';
        return;
    end
    paceStart(app);
    while true
        if ~motionOk(app)
            res = 'hold';
            break;
        end
        [op, st] = rotaryOpStep(app, op);
        simTick(app);
        if strcmp(st, 'done')
            break;
        end
    end
    releaseAxis(app, 3);
    updateAll(app);
end
