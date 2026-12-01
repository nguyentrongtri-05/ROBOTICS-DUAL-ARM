function [op, st] = taskOpStep(app, op)
% TASKOPSTEP  Tien 1 buoc cho lenh cho cua task con.
%   st = 'run' (chua xong) | 'done' | 'until' | 'alarm'
    switch op.type
        case 'move'
            [op, st] = motionOpStep(app, op);
        case 'rotary'
            [op, st] = rotaryOpStep(app, op);
        case 'timer'
            if app.S.simTime - op.t0 >= op.T - 1e-9
                st = 'done';
            else
                st = 'run';
            end
        case 'wait'
            if evalCond(app, op.cond)
                st = 'done';
            elseif app.S.simTime - op.t0 >= op.tmo - 1e-9
                showStatus(app, sprintf('[%s WAIT TIMEOUT] %s sau %.1f s - tiep tuc.', ...
                    taskName(app.S.curTask), op.cond, op.tmo), 'warn');
                st = 'done';
            else
                st = 'run';
            end
        otherwise
            st = 'done';
    end
end
