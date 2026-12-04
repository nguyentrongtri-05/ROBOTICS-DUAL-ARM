function onLabReport(app, ~, ~)
    if isempty(app.S.lab.result)
        showStatus(app, '[LAB] Hay CHAM DIEM truoc khi xuat bao cao.', 'warn', false);
        return;
    end
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    [fName, fPath] = uiputfile({'*.txt', 'Bao cao (*.txt)'}, 'Xuat bao cao thi nghiem', ...
        fullfile(app.S.jobDir, sprintf('BAOCAO_BAI%d_%s.txt', ex(app.S.lab.id).num, char(datetime('now', 'Format', 'yyyyMMdd_HHmm')))));
    if isequal(fName, 0), return; end
    writeLabReport(app, fullfile(fPath, fName));
end
