function buildKinPanel(app, p3D)
% BUILDKINPANEL  Bang DONG HOC noi tren khung 3D, chia 5 tab: DH, FK, IK, JACOBI, KY DI.
%   Bat / tat bang nut DONG HOC (goc tren phai khung 3D) hoac phim F3.
%   Vi tri cac phan tu tinh theo pixel trong kinLayout (goi lai khi doi kich thuoc).
%   Noi dung cap nhat trong updateKinPanel (chi khi bang dang hien).
    cBg  = [0.10 0.12 0.16];
    cTab = [0.14 0.16 0.21];
    cHd  = [1.00 0.85 0.30];
    cTx  = [0.80 0.86 0.92];

    app.UI.btnKin = mkBtn(p3D, 'DONG HOC', [0.875 0.928 0.117 0.045], [0.36 0.30 0.52], ...
        @(src, evt) onToggleKinPanel(app, src, evt), 8);
    set(app.UI.btnKin, 'Tooltip', 'Bat/tat bang DH / FK / IK / Jacobi / diem ky di (phim tat F3)');

    pK = uipanel('Parent', p3D, 'Title', ' DONG HOC R1 ', ...
        'FontSize', 10, 'FontWeight', 'bold', 'ForegroundColor', cHd, 'BackgroundColor', cBg, ...
        'HighlightColor', [0.45 0.38 0.65], 'BorderType', 'line', ...
        'Units', 'normalized', 'Position', [0.008 0.100 0.50 0.86], 'Visible', 'off', ...
        'SizeChangedFcn', @(~,~) kinLayout(app));
    app.UI.pKin = pK;
    p3D.SizeChangedFcn = @(~,~) kinPlace(app);
    app.UI.btnKinClose = mkBtn(pK, 'X', [0 0 1 1], [0.50 0.22 0.22], @(src, evt) onToggleKinPanel(app, src, evt, false), 9);
    app.UI.lblKinFrame = mkTxt(pK, '', [0 0 1 1], [0.75 0.85 0.95], cBg, 8.5, 'left');
    app.UI.lblKinSing = uicontrol('Parent', pK, 'Style', 'text', 'String', '', ...
        'FontSize', 9, 'FontWeight', 'bold', 'ForegroundColor', 'w', 'BackgroundColor', [0.10 0.45 0.20], ...
        'HorizontalAlignment', 'center', 'Units', 'pixels');

    tg = uitabgroup('Parent', pK, 'Units', 'pixels');
    app.UI.tabsKin = tg;
    tDH = uitab(tg, 'Title', 'DH', 'BackgroundColor', cTab);
    tFK = uitab(tg, 'Title', 'FK', 'BackgroundColor', cTab);
    tIK = uitab(tg, 'Title', 'IK', 'BackgroundColor', cTab);
    tJ  = uitab(tg, 'Title', 'JACOBI', 'BackgroundColor', cTab);
    tS  = uitab(tg, 'Title', 'KY DI', 'BackgroundColor', cTab);
    tg.SelectedTab = tFK;

    jCols = {'S', 'L', 'U', 'R', 'B', 'T'};
    lay = struct('tab', {}, 'items', {});

    % ================= DH =================
    it = {};
    it{end+1} = sec(tDH, 'DH chuan: A_i = Rz(theta).Tz(d).Tx(a).Rx(alpha)   (d, a: mm; goc: deg)');
    app.UI.tblKinDH = tbl(tDH, {'theta', 'theta =', 'd', 'a', 'alpha'}, ...
        {'1 S', '2 L', '3 U', '4 R', '5 B', '6 T'}, {'bank', 'char', 'short', 'short', 'short'}, [1.1 1.6 0.8 0.8 0.9]);
    it{end+1} = app.UI.tblKinDH;
    app.UI.txtKinDH = note(tDH, {''}, 5);
    it{end+1} = app.UI.txtKinDH;
    lblA = mkTxt(tDH, 'Ma tran A_i:', [0 0 1 1], cHd, cTab, 9, 'left');
    app.UI.popKinA = uicontrol('Parent', tDH, 'Style', 'popupmenu', 'FontSize', 8.5, ...
        'String', {'A1 (S)', 'A2 (L)', 'A3 (U)', 'A4 (R)', 'A5 (B)', 'A6 (T)', 'T_base_flange = A1..A6'}, ...
        'Value', 1, 'Callback', @(~,~) updateKinPanel(app));
    it{end+1} = struct('h', [lblA, app.UI.popKinA], 'x', [0 0.30; 0.30 0.70], 'hPx', 24);
    app.UI.tblKinA = tbl(tDH, {'x', 'y', 'z', 'p (mm)'}, {'1', '2', '3', '4'}, {'short', 'short', 'short', 'bank'});
    it{end+1} = app.UI.tblKinA;
    lay(end+1) = struct('tab', tDH, 'items', {it});

    % ================= FK =================
    it = {};
    it{end+1} = sec(tFK, 'Goc khop q (deg)');
    app.UI.tblKinQ = tbl(tFK, jCols, {'q'}, 'bank');
    it{end+1} = app.UI.tblKinQ;
    app.UI.lblKinT = sec(tFK, 'Ma tran bien doi T (R 3x3 | p mm)');
    it{end+1} = app.UI.lblKinT;
    app.UI.tblKinT = tbl(tFK, {'x', 'y', 'z', 'p (mm)'}, {'1', '2', '3', '4'}, {'short', 'short', 'short', 'bank'});
    it{end+1} = app.UI.tblKinT;
    app.UI.lblKinP = sec(tFK, 'Vi tri / huong TCP');
    it{end+1} = app.UI.lblKinP;
    app.UI.tblKinP = tbl(tFK, {'X', 'Y', 'Z', 'Rx', 'Ry', 'Rz'}, {'TCP'}, 'bank');
    it{end+1} = app.UI.tblKinP;
    it{end+1} = note(tFK, {'FK (q -> T):  T = Tbase . A1(q1) . A2(q2) ... A6(q6) . Ttool  (xem tab DH)'}, 2);
    lay(end+1) = struct('tab', tFK, 'items', {it});

    % ================= IK =================
    it = {};
    app.UI.lblKinIKHd = sec(tIK, 'Diem dich');
    it{end+1} = app.UI.lblKinIKHd;
    lbl = {'X mm', 'Y mm', 'Z mm', 'Rx deg', 'Ry deg', 'Rz deg'};
    hL = gobjects(1, 6);
    app.UI.edtKinVal = gobjects(1, 6);
    for k = 1:6
        hL(k) = mkTxt(tIK, lbl{k}, [0 0 1 1], cTx, cTab, 8, 'center');
        app.UI.edtKinVal(k) = uicontrol('Parent', tIK, 'Style', 'edit', 'String', '0.0', ...
            'FontName', 'Consolas', 'FontSize', 9.5, 'BackgroundColor', [0.06 0.08 0.11], ...
            'ForegroundColor', [1.0 0.92 0.45], 'Callback', @(~,~) onKinIK(app, 'solve'));
    end
    xs = [(0:5)' / 6 + 0.004, repmat(1/6 - 0.008, 6, 1)];
    it{end+1} = struct('h', hL, 'x', xs, 'hPx', 18);
    it{end+1} = struct('h', app.UI.edtKinVal, 'x', xs, 'hPx', 26);
    hB = [mkBtn(tIK, 'LAY TCP HIEN TAI', [0 0 1 1], [0.30 0.36 0.42], @(~,~) onKinIK(app, 'tcp'), 8), ...
          mkBtn(tIK, 'GIAI IK',          [0 0 1 1], [0.20 0.52 0.35], @(~,~) onKinIK(app, 'solve'), 8), ...
          mkBtn(tIK, 'DI TOI (MOVJ)',    [0 0 1 1], [0.18 0.48 0.72], @(~,~) onKinIK(app, 'go'), 8)];
    it{end+1} = struct('h', hB, 'x', [0 0.325; 0.3375 0.325; 0.675 0.325], 'hPx', 28);
    it{end+1} = sec(tIK, 'Nghiem q (deg)');
    app.UI.tblKinIK = tbl(tIK, jCols, {'q'}, 'bank');
    it{end+1} = app.UI.tblKinIK;
    app.UI.txtKinIK = note(tIK, {''}, 8);
    it{end+1} = app.UI.txtKinIK;
    lay(end+1) = struct('tab', tIK, 'items', {it});

    % ================= JACOBI =================
    it = {};
    it{end+1} = sec(tJ, 'J(q) tai TCP, he WORLD:   [v ; w] = J . dq/dt');
    app.UI.tblKinJ = tbl(tJ, jCols, {'vx', 'vy', 'vz', 'wx', 'wy', 'wz'}, 'bank');
    it{end+1} = app.UI.tblKinJ;
    app.UI.txtKinJ = note(tJ, {''}, 8);
    it{end+1} = app.UI.txtKinJ;
    lay(end+1) = struct('tab', tJ, 'items', {it});

    % ================= KY DI =================
    it = {};
    it{end+1} = sec(tS, 'Do gan diem ky di (det J = 0)');
    app.UI.tblKinS = tbl(tS, {'Chi so', 'Goc khop', 'Ky di', 'Nguong'}, {'CO TAY', 'KHUYU', 'VAI'}, 'char', [1 1.1 0.9 0.9]);
    it{end+1} = app.UI.tblKinS;
    it{end+1} = note(tS, {
        'CO TAY: truc R va truc T thang hang (B = 90 deg theo goc cua mo phong).'
        '        Chi so = sin goc giua 2 truc.'
        'KHUYU : canh tay tren va duoi thang hang (U = 90 deg). Chi so = sin goc giua 2 doan tay.'
        'VAI   : tam co tay nam tren truc S. Chi so = khoang cach (mm).'
        ''
        'Gan ky di, MOVL / MOVC doi 1 khop quay rat nhanh -> alarm AL3003.'
        'MOVJ khong bi vi noi suy goc khop, khong giai IK doc duong.'
        }, 10);
    lay(end+1) = struct('tab', tS, 'items', {it});

    app.UI.kinLay = lay;
end

function h = sec(parent, str)
    h = mkTxt(parent, str, [0 0 1 1], [1.00 0.85 0.30], parent.BackgroundColor, 9, 'left');
end

function h = tbl(parent, cols, rows, colFmt, weights)
% colFmt: 1 dinh dang cho moi cot ('bank' = 2 so le) hoac cell theo tung cot
% weights: ti le do rong cot (luu trong UserData, kinLayout dung)
    nC = numel(cols);
    if ischar(colFmt), colFmt = repmat({colFmt}, 1, nC); end
    if nargin < 5, weights = ones(1, nC); end
    if all(strcmp(colFmt, 'char'))
        data = repmat({''}, numel(rows), nC);
    else
        data = [];
    end
    h = uitable('Parent', parent, 'ColumnName', cols, 'RowName', rows, ...
        'Data', data, 'ColumnFormat', colFmt, 'UserData', weights, ...
        'FontName', 'Consolas', 'FontSize', 8.5, 'ColumnEditable', false, ...
        'BackgroundColor', [0.07 0.09 0.12; 0.10 0.12 0.16], 'ForegroundColor', [0.85 0.95 1.00]);
end

function h = note(parent, str, nLines)
    h = uicontrol('Parent', parent, 'Style', 'text', 'String', str, 'FontSize', 8.5, ...
        'ForegroundColor', [0.80 0.86 0.92], 'BackgroundColor', parent.BackgroundColor, ...
        'HorizontalAlignment', 'left', 'UserData', nLines);
end
