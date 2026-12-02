function t = stepSubTask(app, t)
% STEPSUBTASK  Chay task con trong 1 nhip 20 ms (ngu canh task da nap vao app.S).
%   - Lenh khong chuyen dong ton 4 ms -> toi da 5 lenh / nhip.
%   - Lenh can thoi gian (MOVx, WAIT, TIMER, PULSE) tao "lenh cho" t.op,
%     moi nhip tien them 1 buoc; xong thi chay tiep dong sau.
%   - Moi nhip truc chi di chuyen toi da 1 buoc.
    budget = 5;
    moved = false;
    while true
        if ~isempty(t.op)
            isMove = strcmp(t.op.type, 'move');
            if isMove && moved, break; end
            [t.op, st] = taskOpStep(app, t.op);
            if isMove && ~strcmp(st, 'until'), moved = true; end
            if strcmp(st, 'run') || strcmp(st, 'alarm')
                break;
            end
            t = finishOp(app, t);
            continue;
        end
        if budget <= 0 || ~motionOk(app), break; end
        [res, didWork, lin] = subExec(app);
        if didWork
            budget = budget - 1;
            t.line = lin;
        end
        switch res
            case 'ok'
                continue;
            case 'op'
                op = app.S.pendingOp;
                app.S.pendingOp = [];
                if isfield(op, 'rIdx') && ~claimAxis(app, op.rIdx)
                    break;
                end
                t.op = op;
                t.opNextPc = app.S.opNextPc;
            case 'end'
                if strcmp(t.kind, 'cab')
                    [t, again] = endCabCycle(app, t);
                    if again, continue; end
                    break;
                end
                t.state = 'done';
                t.line = 'END';
                showStatus(app, sprintf('[SUB%d] JOB:%s ket thuc.', t.slot, t.job), 'ok');
                logEvent(app, sprintf('SUB%d (JOB:%s) ket thuc', t.slot, t.job));
                break;
            case 'pause'
                if strcmp(t.kind, 'cab')
                    % PAUSE trong job cua tu khac: chi tu do dung, START tren pendant cua tu do de chay tiep
                    t.state = 'hold';
                    showStatus(app, sprintf('[TU %d PAUSE] JOB %s dung - nhan START tren pendant TU %d.', ...
                        t.cab, t.job, t.cab), 'warn');
                    logEvent(app, sprintf('TU %d: PAUSE trong job %s', t.cab, t.job));
                    break;
                end
                app.S.holdReq = true;
                break;
            otherwise   % alarm / hold
                break;
        end
    end
end

function [t, again] = endCabCycle(app, t)
    % Job cua tu dieu khien khac toi END: dem chu ky, AUTO thi chay lai tu dong 0000
    cab = t.cab;
    ct = app.S.simTime - t.cycleStart;
    n = cabGetField(app, cab, 'cycleCount') + 1;
    cabSetField(app, cab, 'cycleCount', n);
    cabSetField(app, cab, 'lastCycleTime', ct);
    lr = cabGetField(app, cab, 'lastRun');     % ban ghi lan chay (cham bai lab doc lastRun TU 1)
    if ~isempty(lr)
        lr.cycleTimes(end+1) = ct;
        if ~strcmp(t.cycleMode, 'AUTO')
            lr.endSim = app.S.simTime;
            lr.stopReason = 'end';
        end
        cabSetField(app, cab, 'lastRun', lr);
    end
    logEvent(app, sprintf('TU %d: ket thuc chu ky #%d cua %s - %.2f s (mo phong)', cab, n, t.job, ct));
    again = strcmp(t.cycleMode, 'AUTO');
    if again
        t.ctx = struct('prog', t.ctx.prog, 'pc', 1, 'isMain', true);
        t.stack = {};
        t.cycleStart = app.S.simTime;
        % Ngu canh task dang nap trong app.S (subExec doc app.S.ctx): phai dat lai o day,
        % neu khong vong lap chay lai dong END mai (chu ky 0.00 s lien tiep).
        app.S.ctx = t.ctx;
        app.S.stack = t.stack;
        return;
    end
    t.state = 'done';
    t.line = 'END';
    t.ctx.pc = 1;
    showStatus(app, sprintf('[TU %d END] Hoan thanh JOB %s - chu ky #%d: %.2f s (mo phong).', cab, t.job, n, ct), 'ok');
end

function t = finishOp(app, t)
    if isfield(t.op, 'rIdx')
        releaseAxis(app, t.op.rIdx);
    end
    if isfield(t.op, 'offOut') && t.op.offOut > 0
        setOutput(app, t.op.offOut, false);    % ket thuc PULSE
    end
    t.op = [];
    app.S.ctx.pc = t.opNextPc;
end

function [res, didWork, lin] = subExec(app)
    % Giong execStep nhung khong doi con tro / nhan cua job chinh
    prog = app.S.ctx.prog;
    pc = app.S.ctx.pc;
    didWork = false;
    lin = '';
    if pc < 1 || pc > numel(prog.lines)
        res = popOrEnd(app);
        return;
    end
    lin = sprintf('%s [%04d]: %s', prog.name, pc - 1, prog.lines{pc});
    [r, nextPc, didWork] = execInstr(app, prog.lines{pc}, pc, prog);
    switch r
        case 'next'
            app.S.ctx.pc = nextPc;
            res = 'ok';
        case 'end'
            res = popOrEnd(app);
        case 'call'
            app.S.ctx.pc = nextPc;
            app.S.stack{end+1} = app.S.ctx;
            app.S.ctx = struct('prog', app.S.pendingCall, 'pc', 1, 'isMain', false);
            res = 'ok';
        case 'op'
            app.S.opNextPc = nextPc;    % con tro giu nguyen toi khi lenh cho xong
            res = 'op';
        case 'pause'
            app.S.ctx.pc = nextPc;
            res = 'pause';
        otherwise
            res = r;
    end
end

function res = popOrEnd(app)
    if isempty(app.S.stack)
        res = 'end';
    else
        app.S.ctx = app.S.stack{end};
        app.S.stack(end) = [];
        res = 'ok';
    end
end
