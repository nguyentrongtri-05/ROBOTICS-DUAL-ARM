function resetTasks(app, scope)
% RESETTASKS  Huy cac task cua tu dieu khien dang hien (task con PSTART va job chay nen cua
%   tu do) va giai phong truc. scope = 'all': huy moi task (reset phong thi nghiem).
%   Goi khi dat lai con tro / nap job moi / reset cell.
    if nargin < 2, scope = ''; end
    keep = true(1, numel(app.S.tasks));
    for i = 1:numel(app.S.tasks)
        t = app.S.tasks{i};
        if strcmp(scope, 'all') || t.cab == app.S.viewCab
            keep(i) = false;
            app.S.axisOwner(app.S.axisOwner == t.slot) = -1;
        end
    end
    app.S.tasks = app.S.tasks(keep);
    app.S.axisOwner(app.S.axisOwner == 0) = -1;
    if strcmp(scope, 'all')
        app.S.axisOwner = [-1 -1 -1];
    end
    app.S.subLine = '-';     % ep updateTaskLabel ve lai (an dong SUB)
    updateTaskLabel(app);
end
