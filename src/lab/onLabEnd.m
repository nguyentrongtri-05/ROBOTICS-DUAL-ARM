function onLabEnd(app, ~, ~)
    if isBusy(app), return; end
    app.S.lab.id = 0;
    app.S.fault.in1Stuck = false;
    restoreLabLot(app);
    set(app.G.hTarget, 'Visible', 'off');
    app.UI.lblLabScore.String = 'Khong co bai dang lam.';
    showStatus(app, '[LAB] Da ket thuc bai thi nghiem, go bo loi gia lap.', 'ok');
    updateAll(app);
end
