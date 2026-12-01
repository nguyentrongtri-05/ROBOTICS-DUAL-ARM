function onLoadDefaultInform(app, ~, ~)
% ONLOADDEFAULTINFORM  Nut MAU LAB: nap job mau cho CA HAI tu dieu khien
%   TU 1: LAB_WORKCELL_AUTO (R1 + Truc A), TU 2: LAB_R2_AUTO (R2). Tu kia chi duoc nap khi
%   job cua no khong chay. Job cua tu dang hien co the UNDO.
    if ~canEdit(app), return; end
    syncFromText(app);
    pushJobUndo(app);
    [L, N, F] = defaultCabJob(app, app.S.viewCab);
    cabLoadJob(app, app.S.viewCab, L, N, F);
    oc = 3 - app.S.viewCab;
    [L, N, F] = defaultCabJob(app, oc);
    okOther = cabLoadJob(app, oc, L, N, F);
    msg = sprintf('[INFORM] Da nap job mau TU %d: %s', app.S.viewCab, app.S.jobName);
    if okOther
        msg = sprintf('%s; TU %d: %s', msg, oc, N);
    else
        msg = sprintf('%s (TU %d dang chay - giu job cu)', msg, oc);
    end
    showStatus(app, [msg, ' - co the UNDO.'], 'ok');
end

function [L, N, F] = defaultCabJob(app, cab)
    if cab == 1
        L = getDefaultInformProgram();
        N = 'LAB_WORKCELL_AUTO';
        F = app.jbiFileDefault;
    else
        N = 'LAB_R2_AUTO';
        F = fullfile(app.baseDir, [N, '.JBI']);
        L = getBuiltinJob(N);
    end
end
