function refreshRegList(app, force)
    snap = [app.S.regI(1:10), app.S.regB(1:5), app.S.regR(1:5)];
    if ~force && isfield(app.S, 'regCache') && isequal(snap, app.S.regCache), return; end
    app.S.regCache = snap;
    items = cell(20, 1);
    for k = 1:10
        items{k} = sprintf('I%03d = %d', k - 1, app.S.regI(k));
    end
    for k = 1:5
        items{10 + k} = sprintf('B%03d = %d', k - 1, app.S.regB(k));
        items{15 + k} = sprintf('R%03d = %.3f', k - 1, app.S.regR(k));
    end
    app.UI.lstRegs.String = items;
end
