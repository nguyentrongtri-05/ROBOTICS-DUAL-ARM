function logEvent(app, msg)
    stamp = char(datetime('now', 'Format', 'HH:mm:ss'));
    app.S.log = [{sprintf('%s  %s', stamp, msg)}; app.S.log(:)];
    if numel(app.S.log) > 400
        app.S.log = app.S.log(1:400);
    end
    refreshLogList(app);
end
