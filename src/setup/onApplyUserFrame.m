function onApplyUserFrame(app, ~, ~)
    if isBusy(app), return; end
    vals = arrayfun(@(h) str2double(h.String), app.UI.edtUF);
    if any(isnan(vals))
        showStatus(app, '[USER#1] Gia tri khong hop le!', 'warn', false);
        return;
    end
    app.S.userFrameDef = vals;
    applyUserFrameT(app, userFrameFromDef(vals));
    showStatus(app, sprintf('[USER#1] Goc (%.1f, %.1f, %.1f) mm, Rz = %.1f deg.', vals), 'ok');
end
