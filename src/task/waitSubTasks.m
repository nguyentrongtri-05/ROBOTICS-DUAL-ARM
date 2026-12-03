function res = waitSubTasks(app, slot)
% WAITSUBTASKS  Job chinh cho task con ket thuc (PWAIT SUBn; slot = 0 -> cho tat ca).
%   Trong luc cho, mo phong van chay (task con tiep tuc qua simTick).
    res = 'next';
    if ~anyAlive(app, slot), return; end
    if ~strcmp(app.S.mode, 'PLAY')
        % Task con chi chay o PLAY -> trong TEACH (FWD) khong cho, tranh treo
        showStatus(app, '[PWAIT] TEACH: task con khong chay - bo qua lenh cho.', 'warn');
        return;
    end
    shown = false;
    if ~app.S.running, paceStart(app); end   % dang chay: giu moc dieu nhip cua runProgram
    while anyAlive(app, slot)
        if ~shown
            if slot > 0
                showStatus(app, sprintf('[PWAIT] Cho SUB%d ket thuc ...', slot), 'ok');
            else
                showStatus(app, '[END] Cho cac task con (SUB) ket thuc ...', 'ok');
            end
            shown = true;
        end
        if ~motionOk(app)
            res = 'hold';
            return;
        end
        simTick(app);
    end
end

function tf = anyAlive(app, slot)
    tf = false;
    for i = 1:numel(app.S.tasks)
        t = app.S.tasks{i};
        if strcmp(t.kind, 'sub') && (slot == 0 || t.slot == slot) && strcmp(t.state, 'run')
            tf = true;
            return;
        end
    end
end
