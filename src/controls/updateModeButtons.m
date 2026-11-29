function updateModeButtons(app)
    if strcmp(app.S.mode, 'TEACH')
        app.UI.btnTeach.BackgroundColor = [0.92 0.58 0.12]; app.UI.btnTeach.ForegroundColor = 'k';
        app.UI.btnPlay.BackgroundColor = [0.26 0.30 0.38];  app.UI.btnPlay.ForegroundColor = 'w';
        app.UI.btnStart.BackgroundColor = [0.18 0.32 0.24];
    else
        app.UI.btnTeach.BackgroundColor = [0.26 0.30 0.38]; app.UI.btnTeach.ForegroundColor = 'w';
        app.UI.btnPlay.BackgroundColor = [0.15 0.75 0.35];  app.UI.btnPlay.ForegroundColor = 'k';
        app.UI.btnStart.BackgroundColor = [0.10 0.62 0.28];
    end
end
