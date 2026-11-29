function showStatus(app, msg, level, doLog)
    if nargin < 3, level = 'ok'; end
    if nargin < 4, doLog = ~strcmp(level, 'ok'); end
    if isempty(app.fig) || ~isvalid(app.fig), return; end
    app.UI.lblStatus.String = msg;
    switch level
        case 'ok'
            app.UI.lblStatus.ForegroundColor = [0.35 1.0 0.55];
            app.UI.lblStatus.BackgroundColor = [0.04 0.18 0.11];
        case 'warn'
            app.UI.lblStatus.ForegroundColor = [1.0 0.88 0.30];
            app.UI.lblStatus.BackgroundColor = [0.24 0.18 0.05];
        case 'err'
            app.UI.lblStatus.ForegroundColor = [1.0 0.40 0.40];
            app.UI.lblStatus.BackgroundColor = [0.28 0.06 0.06];
    end
    mirrorStatus3D(app);
    if doLog
        logEvent(app, msg);
    end
end
