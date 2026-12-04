function buildLabTab(app, t, cBG)
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    mkTxt(t, 'Bai:', [0.010 0.925 0.050 0.06], [1 0.85 0.35], cBG, 8, 'left');
    app.UI.popLab = uicontrol('Parent', t, 'Style', 'popupmenu', 'String', {ex.title}, 'Value', 1, ...
        'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
        'Position', [0.060 0.925 0.480 0.068], 'Callback', @(src, evt) onLabSelect(app, src, evt));
    mkTxt(t, 'Ho ten/MSSV:', [0.550 0.925 0.140 0.06], 'w', cBG, 8, 'left');
    app.UI.edtStudent = mkEdit(t, '', [0.690 0.925 0.300 0.068], '', [0.95 0.95 0.70]);
    app.UI.lblLabDesc = mkTxt(t, ex(1).desc, [0.010 0.430 0.980 0.485], [0.85 0.90 0.95], [0.10 0.13 0.17], 8, 'left');
    app.UI.lblLabDesc.FontWeight = 'normal';
    mkBtn(t, 'BAT DAU BAI', [0.010 0.330 0.235 0.085], [0.18 0.55 0.32], @(src, evt) onLabStart(app, src, evt), 8.5);
    mkBtn(t, 'CHAM DIEM', [0.255 0.330 0.235 0.085], [0.20 0.45 0.72], @(src, evt) onLabGrade(app, src, evt), 8.5);
    mkBtn(t, 'XUAT BAO CAO', [0.500 0.330 0.235 0.085], [0.40 0.36 0.50], @(src, evt) onLabReport(app, src, evt), 8.5);
    mkBtn(t, 'KET THUC BAI', [0.745 0.330 0.245 0.085], [0.45 0.32 0.30], @(src, evt) onLabEnd(app, src, evt), 8.5);
    app.UI.lblLabScore = mkTxt(t, 'Chon bai roi nhan BAT DAU BAI de thiet lap phong thi nghiem.', ...
        [0.010 0.255 0.980 0.060], [1 0.85 0.35], cBG, 8.5, 'left');
    app.UI.lstLabResult = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
        'FontName', 'Consolas', 'FontSize', 8.5, ...
        'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.85 0.95 0.85], ...
        'Units', 'normalized', 'Position', [0.010 0.020 0.980 0.230]);
end
