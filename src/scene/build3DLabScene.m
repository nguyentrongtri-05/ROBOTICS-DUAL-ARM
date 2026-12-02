function G = build3DLabScene(ax, meshDir, S)
    G = struct();
    lt = findobj(ax, 'Type', 'light');
    if ~isempty(lt)
        G.hLight = lt(1);
    end

    % 0. Moi truong nha xuong: san be tong, tuong, hang rao an toan, den, phu kien
    G = buildIndustrialEnv(G, ax);

    % 1. Ban thi nghiem (v9: noi rong sang -X de R1 quay lung ve phia do)
    drawBox(ax, [1.46, 1.10, 0.04], [0.39, -0.02, -0.08], 0, [0.62 0.64 0.66], 1.0);
    drawBox(ax, [1.40, 1.04, 0.004], [0.39, -0.02, -0.059], 0, [0.38 0.46 0.43], 1.0);
    legCoords = [-0.28, -0.50; 1.06, -0.50; -0.28, 0.46; 1.06, 0.46];
    for k = 1:4
        drawBox(ax, [0.06, 0.06, 0.42], [legCoords(k,1), legCoords(k,2), -0.31], 0, [0.34 0.36 0.39], 1.0);
    end
    pR2 = S.T_world_r2(1:3, 4)';
    drawCylinder(ax, 0.085, 0.06, [0.0, 0.0, -0.03], [0.28 0.30 0.33], 1.0);
    drawCylinder(ax, 0.085, 0.06, [pR2(1:2), -0.03], [0.28 0.30 0.33], 1.0);

    % 2. Bang tai chung (v9) doc +Y tai x = S.convX, 2 robot doi dien 2 ben:
    %    cap phoi (OT#5) -> quet ma -> tram 1 (chan bat len OT#4, cam bien IN#1, R1) -> tram 2 (chan cuoi, IN#5, R2)
    cx = S.convX; cy = S.convY; cL = diff(cy); cM = mean(cy);
    drawBox(ax, [0.14, cL, 0.06], [cx, cM, -0.03], 0, [0.56 0.63 0.58], 1.0);
    G.hBelt = drawBox(ax, [0.11, cL - 0.02, 0.004], [cx, cM, 0.001], 0, [0.20 0.22 0.24], 1.0);
    G.hStop1 = hgtransform('Parent', ax);                                 % chan tram 1 (bat len / ha xuong)
    drawBox(G.hStop1, [0.13, 0.008, 0.03], [cx, S.stop1Y + 0.023, 0.016], 0, [0.85 0.68 0.12], 1.0);
    drawBox(ax, [0.13, 0.008, 0.03], [cx, S.stop2Y + 0.023, 0.016], 0, [0.85 0.68 0.12], 1.0);   % chan cuoi
    drawCylinder(ax, 0.006, 0.05, [cx + 0.08, S.stop1Y, 0.025], [0.78 0.25 0.20], 1.0);   % cam bien IN#1 (phia R2)
    drawCylinder(ax, 0.006, 0.05, [cx - 0.08, S.stop2Y, 0.025], [0.78 0.25 0.20], 1.0);   % cam bien IN#5 (phia R1)
    drawBox(ax, [0.06, 0.012, 0.05], [cx, S.convFeedY - 0.034, 0.030], 0, [0.40 0.44 0.50], 1.0);   % pheu cap phoi
    text(ax, cx, S.convFeedY - 0.06, 0.07, 'OT#5 cap phoi', 'Color', [0.15 0.30 0.60], 'FontSize', 7, 'HorizontalAlignment', 'center');
    text(ax, cx + 0.09, S.stop1Y, 0.07, 'IN#1', 'Color', [0.80 0.15 0.15], 'FontSize', 7, 'HorizontalAlignment', 'center');
    text(ax, cx - 0.10, S.stop1Y + 0.03, 0.05, 'OT#4 chan', 'Color', [0.60 0.45 0.05], 'FontSize', 7, 'HorizontalAlignment', 'center');
    text(ax, cx - 0.09, S.stop2Y, 0.07, 'IN#5', 'Color', [0.80 0.15 0.15], 'FontSize', 7, 'HorizontalAlignment', 'center');

    % 2b. Cong quet ma vach (cot phia R2 + dau quet nhin xuong) & 2 thung loai mau
    sy = S.scanY;
    drawBox(ax, [0.020, 0.020, 0.152], [cx + 0.093, sy, 0.016], 0, [0.55 0.58 0.62], 1.0);
    drawBox(ax, [0.130, 0.024, 0.012], [cx + 0.035, sy, 0.086], 0, [0.55 0.58 0.62], 1.0);
    drawBox(ax, [0.060, 0.030, 0.018], [cx - 0.005, sy, 0.077], 0, [0.18 0.20 0.23], 1.0);
    G.hScanLamp = drawBox(ax, [0.012, 0.012, 0.008], [cx + 0.035, sy, 0.096], 0, [0.30 0.32 0.35], 1.0);
    line(ax, [cx cx], [sy sy], [0.068 0.020], 'Color', [1.0 0.2 0.2], 'LineWidth', 1.2, 'LineStyle', ':');
    text(ax, cx + 0.14, sy, 0.10, 'Quet ma', 'Color', [0.70 0.35 0.00], 'FontSize', 7, 'HorizontalAlignment', 'center');
    bg = binGeom();
    G.hBinSamples = cell(1, 2);
    G.hBinText = gobjects(1, 2);
    binOff = [-0.025 -0.015; 0.020 -0.010; -0.015 0.017; 0.025 0.017];
    for b = 1:2
        c = bg.xy(b, :); w = bg.size;
        drawBox(ax, [w(1), w(2), 0.004], [c, -0.055], 0, [0.42 0.20 0.17], 1.0);
        drawBox(ax, [w(1), 0.004, w(3)], [c(1), c(2) - w(2)/2 + 0.002, -0.022], 0, [0.70 0.27 0.20], 1.0);
        drawBox(ax, [w(1), 0.004, w(3)], [c(1), c(2) + w(2)/2 - 0.002, -0.022], 0, [0.70 0.27 0.20], 1.0);
        drawBox(ax, [0.004, w(2), w(3)], [c(1) - w(1)/2 + 0.002, c(2), -0.022], 0, [0.70 0.27 0.20], 1.0);
        drawBox(ax, [0.004, w(2), w(3)], [c(1) + w(1)/2 - 0.002, c(2), -0.022], 0, [0.70 0.27 0.20], 1.0);
        G.hBinSamples{b} = gobjects(1, size(binOff, 1));
        for m = 1:size(binOff, 1)
            G.hBinSamples{b}(m) = hgtransform('Parent', ax, 'Matrix', ...
                trvec2tform_local([c + binOff(m, :), -0.035]) * rotz_tform(0.7 * m) * rotx_tform(pi/2));
            drawCylinder(G.hBinSamples{b}(m), 0.018, 0.036, [0, 0, 0], [0.95 0.75 0.15], 1.0);
            set(G.hBinSamples{b}(m), 'Visible', 'off');
        end
        G.hBinText(b) = text(ax, c(1), c(2), 0.06, sprintf('Thung loai %d (0)', b), 'Color', [0.80 0.18 0.15], ...
            'FontSize', 7, 'HorizontalAlignment', 'center');
    end

    % 3. Danh dau cac tram khay tren mat ban (vang = phia R1, xanh = phia R2; tram xep sang hon cua ra)
    rg = rackGeom();
    sideCol = {[0.95 0.80 0.15], [0.25 0.60 0.90]};
    for k = 1:numel(rg.st)
        s = rg.st(k);
        if strcmp(s.kind, 'drawer'), continue; end
        sz = rg.size(1:2) + 0.012;
        if mod(s.yaw, 180) ~= 0, sz = fliplr(sz); end
        isFill = strcmp(s.kind, 'fill');
        drawStationMark(ax, s.xy, sz, sideCol{s.side} * (0.7 + 0.3 * isFill));
        if isFill
            lbl = sprintf('Tram xep %d (IN#%d)', s.side, 2 + 2 * s.side);
        else
            lbl = sprintf('Cua ra %d', s.side);
        end
        off = rotz_tform(deg2rad(s.yaw)) * [0; -0.08; 0; 1];   % phia doi dien tay cam
        text(ax, s.xy(1) + off(1), s.xy(2) + off(2), 0.0, lbl, 'Color', sideCol{s.side} * 0.75, ...
            'FontSize', 7, 'HorizontalAlignment', 'center');
    end

    % 4a. Bon khay mau 6 vi tri (di chuyen duoc: robot hut tay cam cam khay) - ve trong he khay
    nR = numel(S.racks);
    G.hRack = gobjects(1, nR);
    G.hRackSamples = cell(1, nR);
    rackCol = {[0.62 0.50 0.16], [0.24 0.42 0.64]};
    for r = 1:nR
        col = rackCol{S.racks(r).side};
        G.hRack(r) = hgtransform('Parent', ax, 'Matrix', S.racks(r).T);
        drawBox(G.hRack(r), rg.size, [0, 0, rg.size(3) / 2], 0, col, 1.0);
        G.hRackSamples{r} = gobjects(1, 6);
        for idx = 1:6
            p = rackSlotLocal(idx);
            drawCylinder(G.hRack(r), 0.014, 0.010, [p(1), p(2), 0.0375], col * 0.6, 1.0);
            G.hRackSamples{r}(idx) = drawCylinder(G.hRack(r), 0.012, 0.042, p, [0.95 0.28 0.32], 1.0);
            set(G.hRackSamples{r}(idx), 'Visible', 'off');
        end
        hc = (rg.handleMin + rg.handleMax) / 2;
        hs = rg.handleMax - rg.handleMin;
        for sx = [-1, 1]
            drawBox(G.hRack(r), [0.010, hs(2), hs(3) - 0.010], [sx * (hs(1) / 2 - 0.005), hc(2), hc(3) - 0.005], 0, [0.86 0.55 0.16], 1.0);
        end
        drawBox(G.hRack(r), [hs(1), hs(2), 0.010], [hc(1), hc(2), rg.handleMax(3) - 0.005], 0, [0.86 0.55 0.16], 1.0);
        drawBox(G.hRack(r), [2 * rg.gripHalfLen, 0.006, 0.001], [rg.gripLocal(1), rg.gripLocal(2), rg.gripLocal(3) + 0.0005], 0, [1.0 0.90 0.20], 1.0);
        text('Parent', G.hRack(r), 'Position', [0, -0.075, 0.03], 'String', ['KHAY ' S.racks(r).name], ...
            'Color', col * 0.7, 'FontSize', 7, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    end

    % 4b. May phan tich 2 dau vao (sau cuoi bang tai): moi dau vao 1 ngan keo keo vao +Y + man hinh rieng
    yF = 0.31;                                                          % mat truoc may
    drawBox(ax, [0.80, 0.18, 0.26], [0.28, yF + 0.09, 0.07], 0, [0.80 0.81 0.82], 1.0);
    G.hAnalyzerScreen = gobjects(1, 2);
    G.hDrawer = gobjects(1, 2);
    for i = 1:2
        s = rg.st(rackStation('drawer', i));
        dx = s.xy(1); dy = s.xy(2);
        drawBox(ax, [0.16, 0.004, 0.12], [dx, yF - 0.002, 0.02], 0, [0.26 0.30 0.34], 1.0);
        drawBox(ax, [0.15, 0.004, 0.05], [dx, yF - 0.0045, -0.032], 0, [0.22 0.25 0.30], 1.0);
        G.hAnalyzerScreen(i) = drawBox(ax, [0.12, 0.01, 0.07], [dx, yF - 0.005, 0.135], 0, [0.10 0.65 0.85], 1.0);
        text(ax, dx, yF - 0.02, 0.185, sprintf('DAU VAO %d', i), 'Color', [0.15 0.22 0.32], 'FontSize', 7, ...
            'FontWeight', 'bold', 'HorizontalAlignment', 'center');
        G.hDrawer(i) = hgtransform('Parent', ax);
        drawBox(G.hDrawer(i), [0.170, 0.130, 0.010], [dx, dy, -0.052], 0, [0.58 0.60 0.62], 1.0);
        drawBox(G.hDrawer(i), [0.140, 0.008, 0.044], [dx, dy - 0.069, -0.035], 0, [0.74 0.75 0.76], 1.0);
        drawBox(G.hDrawer(i), [0.050, 0.006, 0.008], [dx, dy - 0.076, -0.030], 0, [0.45 0.50 0.56], 1.0);
    end
    text(ax, 0.28, yF + 0.09, 0.23, 'May Phan Tich (2 dau vao)', 'Color', [0.15 0.22 0.32], 'FontSize', 8, 'HorizontalAlignment', 'center');

    % 4c. Tu dieu khien YRC1000micro
    drawBox(ax, [0.22, 0.16, 0.24], [-0.13, -0.47, 0.06], 0, [0.78 0.79 0.80], 1.0);
    drawBox(ax, [0.14, 0.01, 0.18], [-0.13, -0.385, 0.06], 0, [0.30 0.33 0.36], 1.0);

    % 4d. Den thap 3 tang (goc truoc - phai)
    drawCylinder(ax, 0.012, 0.26, [1.02, -0.45, 0.07], [0.75 0.75 0.78], 1.0);
    G.hLightGreen = drawCylinder(ax, 0.022, 0.04, [1.02, -0.45, 0.22], [0.1 0.95 0.3], 1.0);
    G.hLightYel   = drawCylinder(ax, 0.022, 0.04, [1.02, -0.45, 0.265], [0.55 0.50 0.25], 1.0);
    G.hLightRed   = drawCylinder(ax, 0.022, 0.04, [1.02, -0.45, 0.31], [0.55 0.25 0.25], 1.0);

    % 4e. Vach kinh an toan
    G.hSafetyGlass = hggroup('Parent', ax);
    drawBox(G.hSafetyGlass, [1.42, 0.01, 0.44], [0.39,  0.50, 0.16], 0, [0.70 0.80 0.84], 0.12);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [-0.32, -0.02, 0.16], 0, [0.70 0.80 0.84], 0.12);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [1.10, -0.02, 0.16], 0, [0.70 0.80 0.84], 0.12);

    % 4f. Vung giao thoa (Cube Interference) tren bang tai giua 2 tram gap
    G.hZone = drawBox(ax, S.zoneSize, S.zoneCenter, 0, [1.0 0.60 0.10], 0.07);
    set(G.hZone, 'EdgeColor', [1.0 0.60 0.10], 'EdgeAlpha', 0.7, 'LineStyle', '--');

    % 4g. Hop danh dau vat bi va cham (an khi khong co va cham)
    G.hHitBox = drawBox(ax, [0.01 0.01 0.01], [0 0 0], 0, [1.0 0.15 0.15], 0.35);
    set(G.hHitBox, 'Visible', 'off', 'EdgeColor', [1.0 0.2 0.2], 'EdgeAlpha', 1.0, 'LineWidth', 1.5);

    % 4h. Diem dich cua bai thi nghiem 1 (truc toa do + qua cau vang)
    G.hTarget = hgtransform('Parent', ax, 'Visible', 'off');
    drawCoordFrame(G.hTarget, eye(4), 0.045, 'DICH');
    line('Parent', G.hTarget, 'XData', 0, 'YData', 0, 'ZData', 0, 'Marker', 'o', 'MarkerSize', 9, ...
        'MarkerFaceColor', [1.0 0.85 0.10], 'MarkerEdgeColor', [0.2 0.2 0.2], 'LineStyle', 'none');

    % 5. Phoi mau di dong (bo S.maxSamples doi tuong dung lai cho cac phoi tren day chuyen)
    G.hSamples = gobjects(1, S.maxSamples);
    G.hSampleLabels = cell(1, S.maxSamples);
    for m = 1:S.maxSamples
        hS = hgtransform('Parent', ax, 'Visible', 'off');
        drawCylinder(hS, 0.018, 0.036, [0, 0, 0], [0.95 0.75 0.15], 1.0);
        drawCylinder(hS, 0.012, 0.012, [0, 0, 0.022], [0.92 0.20 0.25], 1.0);
        hLab = drawCylinder(hS, 0.0185, 0.014, [0, 0, 0.002], [0.96 0.96 0.96], 1.0);   % nhan ma vach
        G.hSamples(m) = hS;
        G.hSampleLabels{m} = [hLab; hS.Children(1)];
    end

    % 6. Mesh STL MotoMINI cho R1 & R2
    stlFiles = {'base_link.stl', 'link_1_s.stl', 'link_2_l.stl', 'link_3_u.stl', ...
                'link_4_r.stl', 'link_5_b.stl', 'link_6_t.stl'};
    G.hLinkR1 = gobjects(1, 7);
    G.hLinkR2 = gobjects(1, 7);
    colorR1 = [0.12 0.33 0.66];
    colorR2 = [0.24 0.50 0.72];
    for k = 1:7
        G.hLinkR1(k) = hgtransform('Parent', ax);
        G.hLinkR2(k) = hgtransform('Parent', ax);
        stlPath = fullfile(meshDir, stlFiles{k});
        if isfile(stlPath)
            TR = stlread(stlPath);
            c1 = colorR1;
            c2 = colorR2;
            if k == 7
                c1 = [0.78 0.80 0.84];
                c2 = [0.78 0.80 0.84];
            end
            patch('Parent', G.hLinkR1(k), 'Faces', TR.ConnectivityList, 'Vertices', TR.Points, ...
                'FaceColor', c1, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.35, 'SpecularStrength', 0.35);
            patch('Parent', G.hLinkR2(k), 'Faces', TR.ConnectivityList, 'Vertices', TR.Points, ...
                'FaceColor', c2, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.35, 'SpecularStrength', 0.35);
        end
    end
    drawCylinder(G.hLinkR1(7), 0.012, 0.050, [0, 0, -0.065], [0.25 0.26 0.28], 1.0);
    drawCylinder(G.hLinkR2(7), 0.012, 0.050, [0, 0, -0.065], [0.90 0.42 0.12], 1.0);

    % 7. He truc toa do & nhan
    G.hFramesGroup = hggroup('Parent', ax);
    drawCoordFrame(G.hFramesGroup, eye(4), 0.09, 'WORLD');
    G.hUserFrame = hgtransform('Parent', G.hFramesGroup);
    drawCoordFrame(G.hUserFrame, eye(4), 0.08, 'USER#1');
    set(G.hUserFrame, 'Matrix', S.T_world_user1);
    G.hTcpFrameR1 = hgtransform('Parent', G.hFramesGroup);
    G.hTcpFrameR2 = hgtransform('Parent', G.hFramesGroup);
    drawCoordFrame(G.hTcpFrameR1, eye(4), 0.055, 'TCP1');
    drawCoordFrame(G.hTcpFrameR2, eye(4), 0.055, 'TCP2');

    text(ax, 0.0,  0.0,  0.37, 'ROBOT 1 (R1)', 'Color', [0.08 0.32 0.85], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, pR2(1), pR2(2), 0.37, 'ROBOT 2 (R2)', 'Color', [0.85 0.42 0.00], 'FontWeight', 'bold', 'FontSize', 9);

    % 8. Vet TCP, duong day diem (path preview) & diem con tro
    G.hTrailR1 = plot3(ax, nan, nan, nan, '-', 'Color', [0.00 0.75 0.35], 'LineWidth', 1.8);
    G.hTrailR2 = plot3(ax, nan, nan, nan, '-', 'Color', [1.00 0.50 0.05], 'LineWidth', 1.8);
    G.hPathR1 = plot3(ax, nan, nan, nan, '--o', 'Color', [0.00 0.55 0.92], 'LineWidth', 1.0, ...
        'MarkerSize', 4, 'MarkerFaceColor', [0.00 0.55 0.92]);
    G.hPathR2 = plot3(ax, nan, nan, nan, '--o', 'Color', [0.92 0.62 0.00], 'LineWidth', 1.0, ...
        'MarkerSize', 4, 'MarkerFaceColor', [0.92 0.62 0.00]);
    G.hCursorPt = plot3(ax, nan, nan, nan, 'p', 'MarkerSize', 16, ...
        'MarkerFaceColor', [1.0 1.0 0.2], 'MarkerEdgeColor', [0.2 0.2 0.2]);

    updateEnvCulling(ax, G);
end

function G = buildIndustrialEnv(G, ax)
    % Khung canh nha xuong (chi do hoa, khong tham gia va cham).
    % Tuong/hang rao phia gan camera duoc an tu dong (xem updateEnvCulling).
    xr = [-0.75 1.55]; yr = [-0.95 0.90]; z0 = -0.52; zTop = 0.62;
    fx = [-0.38 1.22]; fy = [-0.66 0.62];          % hang rao an toan quanh o robot
    doorX = [0.72 1.02];                            % cua vao o robot (canh -Y)
    cYellow = [0.86 0.68 0.12]; cDark = [0.16 0.17 0.19];

    % --- San be tong + khe co gian 0.5 m ---
    patch('Parent', ax, 'XData', xr([1 2 2 1]), 'YData', yr([1 1 2 2]), 'ZData', z0 * ones(1, 4), ...
        'FaceColor', [0.55 0.56 0.55], 'EdgeColor', 'none', 'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.45, 'DiffuseStrength', 0.55, 'SpecularStrength', 0.05);
    xs = []; ys = []; zz = z0 + 0.001;
    for x = -0.5:0.5:1.5, xs = [xs, x, x, nan]; ys = [ys, yr, nan]; end %#ok<AGROW>
    for y = -0.5:0.5:0.5, xs = [xs, xr, nan]; ys = [ys, y, y, nan]; end %#ok<AGROW>
    line(ax, xs, ys, zz * ones(size(xs)), 'Color', [0.44 0.45 0.44], 'LineWidth', 0.8);

    % --- Vach son vang quanh o robot (cach hang rao 5 cm) + vach soc vang/den o cua ---
    o = 0.05; w = 0.025; zp = z0 + 0.001;
    lx = fx + [-o o]; ly = fy + [-o o];
    drawFlat(ax, [mean(lx), ly(2)], [diff(lx) + w, w], zp, cYellow);
    drawFlat(ax, [lx(1), mean(ly)], [w, diff(ly) + w], zp, cYellow);
    drawFlat(ax, [lx(2), mean(ly)], [w, diff(ly) + w], zp, cYellow);
    drawFlat(ax, [(lx(1) + doorX(1)) / 2, ly(1)], [doorX(1) - lx(1), w], zp, cYellow);
    drawFlat(ax, [(doorX(2) + lx(2)) / 2, ly(1)], [lx(2) - doorX(2), w], zp, cYellow);
    nS = 10; sw = diff(doorX) / nS;
    for k = 1:nS
        c = cYellow; if mod(k, 2) == 0, c = cDark; end
        drawFlat(ax, [doorX(1) + (k - 0.5) * sw, fy(1)], [sw, 0.10], zp + 0.0005, c);
    end

    % --- 4 phia: tuong + hang rao luoi (moi phia 1 nhom de an/hien theo goc nhin) ---
    sides = {'xmin', 'xmax', 'ymin', 'ymax'};
    for i = 1:4
        E.(sides{i}) = hggroup('Parent', ax);
    end
    t = 0.02; hD = 0.30;                              % do day tuong, chieu cao chan tuong son toi
    wallSpec = { 'xmin', [xr(1) + t/2, mean(yr)], [t, diff(yr)]; ...
                 'xmax', [xr(2) - t/2, mean(yr)], [t, diff(yr)]; ...
                 'ymin', [mean(xr), yr(1) + t/2], [diff(xr), t]; ...
                 'ymax', [mean(xr), yr(2) - t/2], [diff(xr), t] };
    for i = 1:4
        g = E.(wallSpec{i, 1}); c = wallSpec{i, 2}; s = wallSpec{i, 3};
        drawBox(g, [s, hD], [c, z0 + hD / 2], 0, [0.38 0.43 0.46], 1.0);
        drawBox(g, [s, zTop - z0 - hD], [c, (z0 + hD + zTop) / 2], 0, [0.72 0.73 0.72], 1.0);
        drawBox(g, [s + 0.002, 0.018], [c, z0 + hD], 0, cYellow, 1.0);
    end

    fH = 0.80;                                         % chieu cao hang rao
    drawFenceSide(E.xmin, [fx(1) fy(1)], [fx(1) fy(2)], z0, fH, cYellow);
    drawFenceSide(E.xmax, [fx(2) fy(1)], [fx(2) fy(2)], z0, fH, cYellow);
    drawFenceSide(E.ymax, [fx(1) fy(2)], [fx(2) fy(2)], z0, fH, cYellow);
    drawFenceSide(E.ymin, [fx(1) fy(1)], [doorX(1) fy(1)], z0, fH, cYellow);
    drawFenceSide(E.ymin, [doorX(2) fy(1)], [fx(2) fy(1)], z0, fH, cYellow);
    % Cot rem an toan (light curtain) hai ben cua
    for xd = doorX
        drawBox(E.ymin, [0.030 0.030 0.62], [xd, fy(1) - 0.03, z0 + 0.31], 0, cDark, 1.0);
        drawBox(E.ymin, [0.010 0.004 0.54], [xd, fy(1) - 0.047, z0 + 0.31], 0, [0.85 0.40 0.10], 1.0);
    end

    % --- Chi tiet tren tuong sau (+Y) ---
    gY = E.ymax; yW = yr(2) - t;
    drawBox(gY, [2.20 0.08 0.02], [0.40, yW - 0.05, 0.50], 0, [0.58 0.59 0.60], 1.0);        % mang cap
    drawBox(gY, [0.24 0.05 0.32], [0.05, yW - 0.025, -0.06], 0, [0.68 0.69 0.70], 1.0);      % tu dien tong
    drawBox(gY, [0.004 0.002 0.30], [0.05, yW - 0.051, -0.06], 0, [0.35 0.36 0.38], 1.0);
    drawBox(gY, [0.06 0.003 0.05], [0.05, yW - 0.052, 0.04], 0, [0.92 0.78 0.15], 1.0);
    drawCylinder(gY, 0.012, 0.40, [0.11, yW - 0.02, 0.30], [0.52 0.53 0.54], 1.0);           % ong luon day
    text('Parent', gY, 'Position', [0.05, yW - 0.09, 0.15], 'String', 'TU DIEN 380V', 'Color', [0.20 0.22 0.25], ...
        'FontSize', 7, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    drawBox(gY, [0.26 0.006 0.13], [0.55, yW - 0.004, 0.22], 0, [0.92 0.78 0.15], 1.0);       % bien canh bao
    drawBox(gY, [0.24 0.004 0.11], [0.55, yW - 0.008, 0.22], 0, [0.98 0.85 0.20], 1.0);
    text('Parent', gY, 'Position', [0.55, yW - 0.08, 0.22], 'String', {'CANH BAO', 'KHU VUC ROBOT'}, 'Color', [0.10 0.10 0.10], ...
        'FontSize', 7, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    drawBox(gY, [0.22 0.006 0.16], [1.00, yW - 0.004, 0.22], 0, [0.90 0.91 0.92], 1.0);       % bang noi quy
    drawBox(gY, [0.22 0.008 0.035], [1.00, yW - 0.006, 0.282], 0, [0.15 0.35 0.62], 1.0);
    text('Parent', gY, 'Position', [1.00, yW - 0.08, 0.20], 'String', {'NOI QUY', 'AN TOAN', 'LAO DONG'}, 'Color', [0.15 0.30 0.55], ...
        'FontSize', 6.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    % --- Chi tiet tren tuong phai (+X) ---
    gX = E.xmax; xW = xr(2) - t;
    drawBox(gX, [0.016 1.60 0.016], [xW - 0.03, -0.05, 0.05], 0, [0.20 0.40 0.68], 1.0);     % ong khi nen
    drawBox(gX, [0.05 0.07 0.10], [xW - 0.03, -0.45, 0.02], 0, [0.30 0.32 0.35], 1.0);       % bo loc FRL
    drawBox(gX, [0.006 0.18 0.06], [xW - 0.004, 0.66, 0.40], 0, [0.10 0.55 0.28], 1.0);      % bien thoat hiem
    text('Parent', gX, 'Position', [xW - 0.08, 0.66, 0.40], 'String', 'LOI THOAT', 'Color', [0.92 0.95 0.92], 'FontSize', 6.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    drawBox(gX, [0.006 0.10 0.10], [xW - 0.004, -0.30, -0.18], 0, [0.75 0.15 0.12], 1.0);     % bien PCCC
    text('Parent', gX, 'Position', [xW - 0.08, -0.30, -0.18], 'String', 'PCCC', 'Color', [1 1 1], 'FontSize', 6.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    % --- Phu kien tren san (ngoai hang rao) ---
    drawCylinder(ax, 0.035, 0.17, [1.46, -0.30, z0 + 0.085], [0.72 0.12 0.10], 1.0);          % binh chua chay
    drawCylinder(ax, 0.012, 0.03, [1.46, -0.30, z0 + 0.185], cDark, 1.0);
    cWood = [0.55 0.42 0.27]; cBox = [0.66 0.53 0.36]; px = 1.38; py = 0.75;                 % pallet + thung carton
    for dy = [-0.065 0 0.065]
        drawBox(ax, [0.22 0.03 0.04], [px, py + dy, z0 + 0.02], 0, cWood, 1.0);
    end
    drawBox(ax, [0.22 0.17 0.012], [px, py, z0 + 0.046], 0, cWood, 1.0);
    drawBox(ax, [0.10 0.08 0.08], [px - 0.05, py - 0.03, z0 + 0.092], 0, cBox, 1.0);
    drawBox(ax, [0.10 0.08 0.08], [px + 0.055, py - 0.03, z0 + 0.092], 0, cBox, 1.0);
    drawBox(ax, [0.10 0.08 0.08], [px, py + 0.045, z0 + 0.092], 0, cBox, 1.0);
    drawBox(ax, [0.09 0.07 0.07], [px - 0.01, py, z0 + 0.167], 0.25, cBox * 0.95, 1.0);
    hx = 0.87; hy = -0.82;                                                                 % ban dieu khien HMI + E-STOP
    drawBox(ax, [0.16 0.12 0.02], [hx, hy, z0 + 0.01], 0, cDark, 1.0);
    drawBox(ax, [0.05 0.05 0.36], [hx, hy, z0 + 0.20], 0, [0.30 0.32 0.35], 1.0);
    drawBox(ax, [0.18 0.08 0.11], [hx, hy, z0 + 0.43], 0, [0.74 0.75 0.76], 1.0);
    drawBox(ax, [0.12 0.004 0.07], [hx - 0.015, hy - 0.041, z0 + 0.435], 0, [0.12 0.26 0.36], 1.0);
    drawBox(ax, [0.035 0.035 0.012], [hx + 0.06, hy - 0.015, z0 + 0.491], 0, cYellow, 1.0);
    drawCylinder(ax, 0.013, 0.014, [hx + 0.06, hy - 0.015, z0 + 0.504], [0.80 0.10 0.08], 1.0);

    % --- Den tran cong nghiep: treo doc loi di sau/phai (ngoai hang rao, khong che robot) ---
    lampSpec = { E.ymax, [0.42, (fy(2) + yr(2)) / 2], 0; ...
                 E.xmax, [(fx(2) + xr(2)) / 2, -0.02], pi/2 };
    for i = 1:size(lampSpec, 1)
        g = lampSpec{i, 1}; c = lampSpec{i, 2}; yaw = lampSpec{i, 3};
        u = [cos(yaw) sin(yaw)];
        drawBox(g, [1.00 0.09 0.025], [c, 0.585], yaw, [0.50 0.51 0.53], 1.0);
        hd = drawBox(g, [0.95 0.06 0.004], [c, 0.571], yaw, [1.0 0.97 0.88], 1.0);
        set(hd, 'AmbientStrength', 1.0, 'DiffuseStrength', 0.2, 'EdgeColor', 'none');
        for sgn = [-1 1]
            pe = c + sgn * 0.40 * u;
            line('Parent', g, 'XData', pe([1 1]), 'YData', pe([2 2]), 'ZData', [0.598 zTop], ...
                'Color', [0.30 0.30 0.32], 'LineWidth', 1);
        end
    end

    G.hEnv = E;
end

function drawFenceSide(parent, p1, p2, z0, h, cPost)
    % Hang rao luoi: cot vang, thanh ngang tren, tam chan duoi, luoi thep ban trong.
    L = norm(p2 - p1); u = (p2 - p1) / L; yaw = atan2(u(2), u(1));
    nSeg = max(1, ceil(L / 0.45));
    for k = 0:nSeg
        p = p1 + u * (L * k / nSeg);
        drawBox(parent, [0.028 0.028 h], [p, z0 + h / 2], yaw, cPost, 1.0);
    end
    m = (p1 + p2) / 2;
    drawBox(parent, [L 0.022 0.022], [m, z0 + h - 0.011], yaw, cPost, 1.0);
    drawBox(parent, [L 0.006 0.06], [m, z0 + 0.05], yaw, [0.30 0.32 0.35], 1.0);
    zb = z0 + 0.08; zt = z0 + h - 0.03;
    patch('Parent', parent, 'XData', [p1(1) p2(1) p2(1) p1(1)], 'YData', [p1(2) p2(2) p2(2) p1(2)], ...
        'ZData', [zb zb zt zt], 'FaceColor', [0.22 0.24 0.26], 'FaceAlpha', 0.10, ...
        'EdgeColor', 'none', 'FaceLighting', 'none');
    sp = 0.04; X = []; Y = []; Z = [];
    for d = sp:sp:L - sp / 2
        p = p1 + u * d; X = [X, p(1), p(1), nan]; Y = [Y, p(2), p(2), nan]; Z = [Z, zb, zt, nan]; %#ok<AGROW>
    end
    for z = zb:sp:zt
        X = [X, p1(1), p2(1), nan]; Y = [Y, p1(2), p2(2), nan]; Z = [Z, z, z, nan]; %#ok<AGROW>
    end
    line('Parent', parent, 'XData', X, 'YData', Y, 'ZData', Z, 'Color', [0.40 0.42 0.45], 'LineWidth', 0.5);
end

function drawStationMark(ax, cxy, sxy, colorRGB)
    % Khung son tren mat ban danh dau vi tri dat khay
    x = cxy(1) + [-1 1 1 -1 -1] * sxy(1) / 2;
    y = cxy(2) + [-1 -1 1 1 -1] * sxy(2) / 2;
    line(ax, x, y, -0.0565 * ones(1, 5), 'Color', colorRGB, 'LineWidth', 2.0);
end

function drawFlat(parent, cxy, sxy, z, colorRGB)
    % Mang son phang tren san
    x = cxy(1) + [-1 1 1 -1] * sxy(1) / 2;
    y = cxy(2) + [-1 -1 1 1] * sxy(2) / 2;
    patch('Parent', parent, 'XData', x, 'YData', y, 'ZData', z * ones(1, 4), 'FaceColor', colorRGB, ...
        'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'AmbientStrength', 0.5, 'DiffuseStrength', 0.5, ...
        'SpecularStrength', 0.05);
end

function hPatch = drawBox(parent, sz, center, yawRad, colorRGB, alphaVal)
    lx = sz(1)/2; ly = sz(2)/2; lz = sz(3)/2;
    V = [-lx -ly -lz;  lx -ly -lz;  lx  ly -lz; -lx  ly -lz; ...
         -lx -ly  lz;  lx -ly  lz;  lx  ly  lz; -lx  ly  lz];
    R = [cos(yawRad) -sin(yawRad) 0; sin(yawRad) cos(yawRad) 0; 0 0 1];
    V = (R * V')' + center(:)';
    F = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
    hPatch = patch('Parent', parent, 'Vertices', V, 'Faces', F, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, ...
        'EdgeColor', [0.25 0.27 0.30], 'EdgeAlpha', alphaVal * 0.45, ...
        'FaceLighting', 'gouraud', 'AmbientStrength', 0.40, 'DiffuseStrength', 0.65, 'SpecularStrength', 0.2);
end

function hPatch = drawCylinder(parent, radius, height, center, colorRGB, alphaVal)
    nSides = 24;
    theta = linspace(0, 2*pi, nSides+1)';
    theta(end) = [];
    x = radius * cos(theta);
    y = radius * sin(theta);
    zBot = center(3) - height/2;
    zTop = center(3) + height/2;
    V = [[x + center(1), y + center(2), repmat(zBot, nSides, 1)]; ...
         [x + center(1), y + center(2), repmat(zTop, nSides, 1)]];
    F_side = zeros(nSides, 4);
    for i = 1:nSides
        nxt = mod(i, nSides) + 1;
        F_side(i, :) = [i, nxt, nxt + nSides, i + nSides];
    end
    hPatch = patch('Parent', parent, 'Vertices', V, 'Faces', F_side, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.40, 'DiffuseStrength', 0.65, 'SpecularStrength', 0.2);
    patch('Parent', parent, 'Vertices', V(nSides+1:2*nSides, :), 'Faces', 1:nSides, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', ...
        'AmbientStrength', 0.40, 'DiffuseStrength', 0.65, 'SpecularStrength', 0.2);
end

function drawCoordFrame(parent, T, len, labelStr)
    p = T(1:3, 4);
    R = T(1:3, 1:3);
    px = p + R(:,1)*len;
    py = p + R(:,2)*len;
    pz = p + R(:,3)*len;
    line('Parent', parent, 'XData', [p(1) px(1)], 'YData', [p(2) px(2)], 'ZData', [p(3) px(3)], 'Color', [0.92 0.15 0.15], 'LineWidth', 2.2);
    line('Parent', parent, 'XData', [p(1) py(1)], 'YData', [p(2) py(2)], 'ZData', [p(3) py(3)], 'Color', [0.10 0.72 0.20], 'LineWidth', 2.2);
    line('Parent', parent, 'XData', [p(1) pz(1)], 'YData', [p(2) pz(2)], 'ZData', [p(3) pz(3)], 'Color', [0.15 0.42 0.95], 'LineWidth', 2.2);
    if ~isempty(labelStr)
        text('Parent', parent, 'Position', (p + R(:,3)*(len*1.15))', 'String', labelStr, ...
            'Color', [0.55 0.32 0.00], 'FontSize', 7.5, 'FontWeight', 'bold');
    end
end
