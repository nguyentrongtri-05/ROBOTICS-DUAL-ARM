function onExportLog(app, ~, ~)
    [fName, fPath] = uiputfile({'*.txt', 'Text (*.txt)'}, 'Xuat lich su ALARM/LOG', ...
        fullfile(app.S.jobDir, 'PENDANT_LOG.txt'));
    if isequal(fName, 0), return; end
    writeLinesToFile(fullfile(fPath, fName), flipud(app.S.log(:)));
    showStatus(app, ['[LOG] Da xuat lich su ra: ', fName], 'ok');
end
