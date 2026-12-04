function onLabSelect(app, src, ~)
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    k = src.Value;
    app.UI.lblLabDesc.String = ex(k).desc;
    if app.S.lab.id ~= k
        app.UI.lblLabScore.String = sprintf('BAI %d - nhan BAT DAU BAI de thiet lap phong thi nghiem.', ex(k).num);
        app.UI.lstLabResult.String = {''};
    end
end
