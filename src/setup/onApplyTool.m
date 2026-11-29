function onApplyTool(app, ~, ~)
    if isBusy(app), return; end
    vals = arrayfun(@(h) str2double(h.String), app.UI.edtTool);
    if any(isnan(vals))
        showStatus(app, '[TOOL] Gia tri TCP khong hop le!', 'warn', false);
        return;
    end
    app.S.toolOffsetMM = vals;
    refreshJobList(app);
    showStatus(app, sprintf('[TOOL#0] TCP = (%.1f, %.1f, %.1f) mm so voi tool0.', vals), 'ok');
    updateAll(app);
end
