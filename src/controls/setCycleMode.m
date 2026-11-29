function setCycleMode(app, m)
    modes = {'STEP', '1CYCLE', 'AUTO'};
    k = find(strcmpi(modes, m), 1);
    if isempty(k), return; end
    app.UI.popCycle.Value = k;
    app.S.cycleMode = modes{k};
end
