function onToggleRec(app, src, ~)
    app.S.recOn = logical(src.Value);
    showStatus(app, sprintf('[DATA] Ghi du lieu: %s', onOff(app.S.recOn)), 'ok');
end
