function onHelpStartIntro(app, ~, ~)
% ONHELPSTARTINTRO  Nut BAT DAU BAI 0 trong tab HUONG DAN.
    if isBusy(app)
        showStatus(app, '[LAB] Nhan HOLD va doi robot dung truoc.', 'warn', false);
        return;
    end
    app.UI.popLab.Value = 1;
    onLabSelect(app, app.UI.popLab, []);
    onLabStart(app, [], []);
    if app.S.lab.id == 1
        app.UI.tabs.SelectedTab = app.UI.tabLab;
    end
end
