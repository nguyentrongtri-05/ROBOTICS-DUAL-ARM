function cabLeaveVars(app, cab, V)
% CABLEAVEVARS  Cat bien cua tu cab ve S.cabStore{cab} va tra bien cua tu dang hien (xem cabEnterVars).
    if isempty(V), return; end
    F = fieldnames(V);
    for k = 1:numel(F)
        app.S.cabStore{cab}.(F{k}) = app.S.(F{k});
        app.S.(F{k}) = V.(F{k});
    end
end
