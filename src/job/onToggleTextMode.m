function onToggleTextMode(app, ~, ~)
    if isBusy(app), return; end
    if ~app.S.textMode
        app.S.textMode = true;
        app.UI.edtText.String = app.S.jobLines;
        app.UI.edtText.Visible = 'on';
        app.UI.lstJob.Visible = 'off';
        app.UI.btnTextMode.String = 'XONG -> DANH SACH';
        app.UI.btnTextMode.BackgroundColor = [0.70 0.45 0.15];
        showStatus(app, '[TEXT MODE] Sua truc tiep toan bo file .JBI, nhan XONG de bien dich lai.', 'ok');
    else
        syncFromText(app);
        app.S.textMode = false;
        app.UI.edtText.Visible = 'off';
        app.UI.lstJob.Visible = 'on';
        app.UI.btnTextMode.String = 'CHE DO TEXT';
        app.UI.btnTextMode.BackgroundColor = [0.40 0.32 0.50];
        refreshJobList(app);
        showStatus(app, sprintf('[TEXT MODE] Da bien dich: %d dong lenh, %d bien C, %d bien P.', ...
            numel(app.S.prog.lines), app.S.prog.posC.Count, app.S.prog.posP.Count), 'ok');
    end
end
