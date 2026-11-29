function setSimSpeed(app, f)
    vals = [1 2 5 Inf];
    [~, k] = min(abs(vals - f));
    if isinf(f), k = 4; end
    app.UI.popSim.Value = k;
    app.S.rtFactor = vals(k);
end
