function onExportCSV(app, ~, ~)
    if app.S.rec.n == 0
        showStatus(app, '[DATA] Chua co du lieu - hay chay job hoac FWD truoc.', 'warn', false);
        return;
    end
    [fName, fPath] = uiputfile({'*.csv', 'CSV (*.csv)'}, 'Xuat du lieu mo phong', ...
        fullfile(app.S.jobDir, sprintf('DATA_%s.csv', app.S.jobName)));
    if isequal(fName, 0), return; end
    exportCSVTo(app, fullfile(fPath, fName));
end
