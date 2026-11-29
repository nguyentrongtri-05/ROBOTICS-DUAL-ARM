function onToggleNextNG(app, ~, ~)
    % Danh dau phoi mau cap TIEP THEO bi loi nhan ma vach (de tap nhanh xu ly mau loai)
    app.S.nextNG = ~app.S.nextNG;
    showStatus(app, sprintf('[MAU LOI] Phoi cap tiep theo: %s', onOff(app.S.nextNG, 'LOI NHAN (NG)', 'theo quy luat')), 'ok');
    updateAll(app);
end
