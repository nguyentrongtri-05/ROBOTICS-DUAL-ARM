function [res, didWork] = execStep(app)
    prog = app.S.ctx.prog;
    pc = app.S.ctx.pc;
    didWork = false;
    if pc < 1 || pc > numel(prog.lines)
        res = popOrEnd(app);
        return;
    end
    lin = prog.lines{pc};
    if app.S.ctx.isMain
        showExecLine(app, pc);
        app.UI.lblExecLine.String = sprintf('RUN [%04d/%04d]: %s', pc - 1, numel(prog.lines) - 1, lin);
    else
        app.UI.lblExecLine.String = sprintf('CALL JOB:%s [%04d]: %s', prog.name, pc - 1, lin);
    end
    [r, nextPc, didWork] = execInstr(app, lin, pc, prog);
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
