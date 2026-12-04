function rows = onLabGrade(app, ~, ~)
    rows = {};
    if isBusy(app)
        showStatus(app, '[LAB] Dung chuong trinh (HOLD) truoc khi cham.', 'warn', false);
        return;
    end
    if app.S.lab.id == 0
        showStatus(app, '[LAB] Chon bai va nhan BAT DAU BAI truoc.', 'warn', false);
        return;
    end
    % Cham theo job cua TU 1 (ban ghi lastRun cua TU 1 gom ca mau R2 xep vao khay)
    if app.S.viewCab ~= 1 && ~switchPendant(app, 1)
        return;
    end
    rows = gradeExercise(app, app.S.lab.id);
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    num = ex(app.S.lab.id).num;
    app.S.lab.result = rows;
    pass = cell2mat(rows(:, 3));
    counted = ~isnan(pass);
    nOk = sum(pass(counted) == 1);
    nAll = sum(counted);
    items = cell(size(rows, 1), 1);
    for k = 1:size(rows, 1)
        if isnan(rows{k, 3})
            tag = '[INFO] ';
        elseif rows{k, 3}
            tag = '[DAT]  ';
        else
            tag = '[CHUA] ';
        end
        items{k} = sprintf('%s%-42s %s', tag, rows{k, 1}, rows{k, 2});
    end
    app.UI.lstLabResult.String = items;
    app.UI.lstLabResult.Value = 1;
    if nOk == nAll
        verdict = 'DAT';
    else
        verdict = 'CHUA DAT';
    end
    app.UI.lblLabScore.String = sprintf('KET QUA BAI %d: %d/%d tieu chi -> %s', num, nOk, nAll, verdict);
    showStatus(app, sprintf('[LAB] Bai %d: %d/%d tieu chi dat -> %s', num, nOk, nAll, verdict), ...
        onOff(nOk == nAll, 'ok', 'warn'));
    logEvent(app, sprintf('Cham bai %d: %d/%d -> %s', num, nOk, nAll, verdict));
end
