function onCheckJob(app, ~, ~)
    syncFromText(app);
    [errs, warns] = collectJobIssues(app);
    % LOG hien dong moi nhat o tren: ghi nguoc de LOI dau tien nam tren cung
    for k = numel(warns):-1:1
        logEvent(app, ['CHECK canh bao: ', warns{k}]);
    end
    for k = numel(errs):-1:1
        logEvent(app, ['CHECK loi: ', errs{k}]);
    end
    L = app.S.prog.lines;
    if ~isempty(errs)
        showStatus(app, sprintf('[CHECK] %d loi, %d canh bao - xem tab ALARM / LOG. Loi dau: %s', ...
            numel(errs), numel(warns), errs{1}), 'err', false);
    elseif ~isempty(warns)
        showStatus(app, sprintf('[CHECK OK] Khong co loi, %d canh bao - xem tab ALARM / LOG. %s', ...
            numel(warns), warns{1}), 'warn', false);
    else
        showStatus(app, sprintf('[CHECK OK] Job %s: %d dong, %d bien C, %d bien P - khong co loi.', ...
            app.S.jobName, numel(L), app.S.prog.posC.Count, app.S.prog.posP.Count), 'ok');
    end
end
