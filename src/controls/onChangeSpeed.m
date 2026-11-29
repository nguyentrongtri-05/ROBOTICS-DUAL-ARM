function onChangeSpeed(app, src, ~)
    app.S.spdLevel = src.Value;
    names = {'INCH', 'LOW', 'MED', 'HIGH'};
    [dJ, dL] = getJogSteps(app);
    showStatus(app, sprintf('[SPEED] Toc do tay %s: buoc %.1f deg / %.1f mm moi lan nhan.', ...
        names{app.S.spdLevel}, dJ, dL*1000), 'ok');
    updateAll(app);
end
