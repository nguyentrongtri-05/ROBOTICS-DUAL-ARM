function writeLabReport(app, p)
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    rows = app.S.lab.result;
    L = {'=== BAO CAO THI NGHIEM AO - YASKAWA MOTOMINI LAB WORKCELL ==='; ...
         ['Sinh vien      : ', strtrim(app.UI.edtStudent.String)]; ...
         ['Thoi gian      : ', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'))]; ...
         ['Bai thi nghiem : ', ex(app.S.lab.id).title]; ...
         ['Ket qua        : ', app.UI.lblLabScore.String]; ''; '--- TIEU CHI ---'};
    for k = 1:size(rows, 1)
        if isnan(rows{k, 3}), tag = 'INFO'; elseif rows{k, 3}, tag = 'DAT '; else, tag = 'CHUA'; end
        L{end+1, 1} = sprintf('[%s] %-42s %s', tag, rows{k, 1}, rows{k, 2}); %#ok<AGROW>
    end
    lr = app.S.lastRun;
    if ~isempty(lr)
        L = [L; {''; '--- LAN CHAY GAN NHAT ---'; ...
            sprintf('Job %s | %s | OVR min %d%% | ket thuc: %s | %d alarm', lr.job, lr.mode, lr.minOvr, lr.stopReason, lr.alarms); ...
            sprintf('Thoi gian mo phong: %.2f -> %.2f s', lr.startSim, lr.endSim)}];
        for k = 1:numel(lr.places)
            pp = lr.places{k};
            L{end+1, 1} = sprintf('  Dat mau R%d t=%.2f s -> %s | sai so %.2f mm | tha %.2f mm | %s', ...
                pp.robot, pp.t, pp.kind, pp.err, pp.drop, onOff(pp.ok, 'OK', 'LOI')); %#ok<AGROW>
        end
        L = [L; {''; '--- JOB DA CHAY ---'}; lr.jobLines(:)];
    end
    writeLinesToFile(p, L);
    showStatus(app, ['[LAB] Da xuat bao cao: ', p], 'ok');
    logEvent(app, ['Xuat bao cao thi nghiem: ', p]);
end
