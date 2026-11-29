function onToggleAnalyzer(app, ~, ~)
    app.S.analyzerReady = ~app.S.analyzerReady;
    showStatus(app, sprintf('[ANALYZER] May phan tich san sang (IN#8) = %s', onOff(app.S.analyzerReady)), 'ok');
    updateAll(app);
end
