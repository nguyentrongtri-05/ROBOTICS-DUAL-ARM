function buildSetupTab(app, t, cBG)
    cH = [1 0.85 0.35];
    mkTxt(t, 'TOOL#0 - Diem TCP so voi mat bich tool0 (mm)', [0.010 0.915 0.980 0.06], cH, cBG, 8, 'left');
    lblT = {'X', 'Y', 'Z'};
    app.UI.edtTool = gobjects(1, 3);
    for kt = 1:3
        mkTxt(t, [lblT{kt} '='], [0.010 + (kt-1)*0.165, 0.835, 0.035, 0.06], 'w', cBG, 8, 'left');
        app.UI.edtTool(kt) = mkEdit(t, sprintf('%.1f', app.S.toolOffsetMM(kt)), ...
            [0.045 + (kt-1)*0.165, 0.835, 0.120, 0.07], '', [0.4 1 0.7]);
    end
    mkBtn(t, 'AP DUNG TOOL', [0.510 0.835 0.240 0.075], [0.25 0.45 0.60], @(src, evt) onApplyTool(app, src, evt), 8);
    mkBtn(t, 'MAC DINH (Z=50)', [0.755 0.835 0.235 0.075], [0.32 0.36 0.44], @(src, evt) onDefaultTool(app, src, evt), 8);

    mkTxt(t, 'USER#1 - Goc toa do (mm) & goc xoay Rz (deg) so voi WORLD', [0.010 0.745 0.980 0.06], cH, cBG, 8, 'left');
    lblU = {'X', 'Y', 'Z', 'Rz'};
    app.UI.edtUF = gobjects(1, 4);
    for ku = 1:4
        mkTxt(t, [lblU{ku} '='], [0.010 + (ku-1)*0.125, 0.665, 0.035, 0.06], 'w', cBG, 8, 'left');
        app.UI.edtUF(ku) = mkEdit(t, sprintf('%.1f', app.S.userFrameDef(ku)), ...
            [0.042 + (ku-1)*0.125, 0.665, 0.080, 0.07], '', [0.4 1 0.7]);
    end
    mkBtn(t, 'AP DUNG USER#1', [0.510 0.665 0.480 0.075], [0.25 0.45 0.60], @(src, evt) onApplyUserFrame(app, src, evt), 8);
    mkTxt(t, 'Day USER#1 bang 3 diem (TCP robot dang chon):', [0.010 0.585 0.980 0.06], [0.8 0.9 1], cBG, 7.8, 'left');
    mkBtn(t, 'DAY ORG', [0.010 0.500 0.235 0.075], [0.45 0.30 0.25], @(~,~) onTeachUFPoint(app, 1), 8);
    mkBtn(t, 'DAY XX',  [0.250 0.500 0.235 0.075], [0.55 0.25 0.25], @(~,~) onTeachUFPoint(app, 2), 8);
    mkBtn(t, 'DAY XY',  [0.490 0.500 0.235 0.075], [0.25 0.50 0.30], @(~,~) onTeachUFPoint(app, 3), 8);
    mkBtn(t, 'TINH UF#1', [0.730 0.500 0.260 0.075], [0.20 0.40 0.70], @(src, evt) onCalcUserFrame(app, src, evt), 8);
    app.UI.lblUFPts = mkTxt(t, 'ORG: ---   XX: ---   XY: ---', [0.010 0.430 0.980 0.06], [0.75 0.85 0.95], cBG, 7.8, 'left');
    app.UI.lblUFPts.FontName = 'Consolas';

    mkTxt(t, 'HOME / AN TOAN', [0.010 0.350 0.980 0.06], cH, cBG, 8, 'left');
    mkBtn(t, 'DAT HOME = TU THE HIEN TAI', [0.010 0.265 0.485 0.075], [0.40 0.36 0.50], @(src, evt) onSetHome(app, src, evt), 8);
    mkBtn(t, 'VE HOME CA 2 ROBOT', [0.505 0.265 0.485 0.075], [0.28 0.42 0.58], @(src, evt) onHomeAll(app, src, evt), 8);
    app.UI.chkZone2 = mkChk(t, 'Vung giao thoa giua 2 tram gap (Cube)', [0.010 0.185 0.485 0.065], app.S.zoneEnable, @(src, evt) onToggleSafety(app, src, evt), cBG);
    app.UI.chkColl = mkChk(t, 'Phat hien va cham R1 - R2', [0.505 0.185 0.485 0.065], app.S.collEnable, @(src, evt) onToggleSafety(app, src, evt), cBG);
    app.UI.chkEnv = mkChk(t, 'Va cham moi truong (ban, bang tai, 2 khay, thung loai, may PT, tu, cot den, vach kinh, phoi)', ...
        [0.010 0.115 0.980 0.065], app.S.envCollEnable, @(src, evt) onToggleSafety(app, src, evt), cBG);
    mkBtn(t, 'RESET TOAN BO CELL (robot, phoi, I/O, bien)', [0.010 0.020 0.980 0.085], [0.55 0.25 0.20], @(src, evt) onResetCell(app, src, evt), 8.5);
end
