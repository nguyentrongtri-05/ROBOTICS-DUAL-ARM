function V = cabEnterVars(app, cab)
% CABENTERVARS  Nap bien I/B/R/P va OVR cua tu cab (khong phai tu dang hien) vao app.S de task cua
%   tu do chay; V giu bien cua tu dang hien. Tra lai bang cabLeaveVars(app, cab, V).
    V = [];
    if cab == app.S.viewCab, return; end
    F = {'regI', 'regB', 'regR', 'posVarsP', 'ovrPct'};
    C = app.S.cabStore{cab};
    for k = 1:numel(F)
        V.(F{k}) = app.S.(F{k});
        app.S.(F{k}) = C.(F{k});
    end
end
