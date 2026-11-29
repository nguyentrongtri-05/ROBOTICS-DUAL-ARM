function onCloseFigure(app, ~, ~)
    app.S.running = false;
    app.S.holdReq = true;
    try
        if ~isempty(app.worldTimer) && isvalid(app.worldTimer)
            stop(app.worldTimer);
            delete(app.worldTimer);
        end
    catch
    end
    if ~isempty(app.fig) && isvalid(app.fig)
        delete(app.fig);
    end
end
