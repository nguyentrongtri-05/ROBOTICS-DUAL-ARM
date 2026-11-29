function refreshLogList(app)
    if ~isfield(app.UI, 'lstLog') || ~isvalid(app.UI.lstLog), return; end
    if isempty(app.S.log)
        app.UI.lstLog.String = {''};
    else
        app.UI.lstLog.String = app.S.log;
    end
    app.UI.lstLog.Value = 1;
end
