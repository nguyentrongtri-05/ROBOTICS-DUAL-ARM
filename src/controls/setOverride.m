function setOverride(app, p)
    vals = [10 25 50 75 100];
    [~, k] = min(abs(vals - p));
    app.UI.popOvr.Value = k;
    app.S.ovrPct = vals(k);
end
