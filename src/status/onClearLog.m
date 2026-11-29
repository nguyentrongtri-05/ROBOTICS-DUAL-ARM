function onClearLog(app, ~, ~)
    app.S.log = {};
    refreshLogList(app);
end
