function buildDataTab(app, t, cBG)
    cH = [1 0.85 0.35];
    mkTxt(t, 'DONG HO MO PHONG CO DINH (buoc 20 ms) & GHI DU LIEU', [0.010 0.915 0.980 0.06], cH, cBG, 8, 'left');
    mkTxt(t, 'Toc do mo phong:', [0.010 0.835 0.200 0.06], 'w', cBG, 8, 'left');
    app.UI.popSim = uicontrol('Parent', t, 'Style', 'popupmenu', ...
        'String', {'Thoi gian thuc (1x)', 'Nhanh 2x', 'Nhanh 5x', 'Toi da (khong cho)'}, 'Value', 1, ...
        'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
        'Position', [0.215 0.835 0.300 0.070], 'Callback', @(src, evt) onSimSpeed(app, src, evt));
    app.UI.chkRec = mkChk(t, 'Ghi du lieu khi robot chay (50 mau/s)', [0.530 0.840 0.460 0.065], app.S.recOn, @(src, evt) onToggleRec(app, src, evt), cBG);
    app.UI.lblSimInfo = mkTxt(t, '', [0.010 0.745 0.980 0.065], [0.55 0.90 1.0], [0.08 0.12 0.16], 8, 'left');
    app.UI.lblSimInfo.FontName = 'Consolas';
    mkBtn(t, 'VE DO THI', [0.010 0.640 0.320 0.090], [0.18 0.48 0.72], @(src, evt) onPlotData(app, src, evt), 8.5);
    mkBtn(t, 'XUAT CSV', [0.340 0.640 0.320 0.090], [0.20 0.52 0.35], @(src, evt) onExportCSV(app, src, evt), 8.5);
    mkBtn(t, 'XOA DU LIEU', [0.670 0.640 0.320 0.090], [0.45 0.32 0.30], @(src, evt) onClearRec(app, src, evt), 8.5);
    info = {
        'Thoi gian chu ky va du lieu deu tinh theo DONG HO MO PHONG: cung mot job luon cho cung ket qua, du may tinh nhanh hay cham.'
        'Toc do mo phong chi doi toc do hien thi (1x = thoi gian thuc), khong doi ket qua do.'
        'Cot CSV: t_s, line (dong lenh), robot, R1_J1..J6, R2_J1..J6 (deg), R1/R2 X Y Z (mm, WORLD), so mau trong 2 khay, OT1..8, IN1..8, vi tri phoi mau (mm), IN9.'
        'Du lieu duoc ghi khi chay job (START / FWD / BWD) va khi robot tu di chuyen (HOME, DI TOI); jog tay khong ghi.'
    };
    mkTxt(t, info, [0.010 0.030 0.980 0.590], [0.80 0.85 0.90], cBG, 8, 'left');
end
