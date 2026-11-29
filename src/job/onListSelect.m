function onListSelect(app, src, ~)
    if app.S.running
        src.Value = app.S.cursor;
        return;
    end
    setCursor(app, src.Value);
end
