function G = build3DLabScene(ax, meshDir, S)
    lt = findobj(ax, 'Type', 'light');
    if ~isempty(lt)
        G.hLight = lt(1);
    end

    % 1. Ban thi nghiem
    drawBox(ax, [1.40, 1.10, 0.04], [0.42, -0.02, -0.08], 0, [0.82 0.85 0.88], 1.0);
    drawBox(ax, [1.34, 1.04, 0.004], [0.42, -0.02, -0.059], 0, [0.18 0.36 0.42], 1.0);
    legCoords = [-0.22, -0.50; 1.06, -0.50; -0.22, 0.46; 1.06, 0.46];
    for k = 1:4
        drawBox(ax, [0.06, 0.06, 0.42], [legCoords(k,1), legCoords(k,2), -0.31], 0, [0.25 0.27 0.32], 1.0);
    end
    drawCylinder(ax, 0.085, 0.06, [0.0, 0.0, -0.03], [0.22 0.25 0.30], 1.0);
    drawCylinder(ax, 0.085, 0.06, [0.58, 0.14, -0.03], [0.22 0.25 0.30], 1.0);

    % 2. Hai bang tai chu L + chan chan phoi (stopper) tai vi tri cam bien
    drawBox(ax, [0.14, 0.56, 0.06], [0.22, -0.14, -0.03], 0, [0.10 0.52 0.32], 1.0);
    G.hBelt1 = drawBox(ax, [0.11, 0.54, 0.004], [0.22, -0.14, 0.001], 0, [0.18 0.22 0.20], 1.0);
    drawBox(ax, [0.14, 0.60, 0.06], [0.64, 0.26, -0.03], -pi/2, [0.08 0.45 0.55], 1.0);
    G.hBelt2 = drawBox(ax, [0.11, 0.58, 0.004], [0.64, 0.26, 0.001], -pi/2, [0.18 0.22 0.24], 1.0);
    drawBox(ax, [0.13, 0.008, 0.03], [0.22, S.conv1StopY + 0.023, 0.016], 0, [0.85 0.65 0.15], 1.0);
    drawBox(ax, [0.008, 0.13, 0.03], [S.conv2StopX + 0.023, 0.26, 0.016], 0, [0.85 0.65 0.15], 1.0);
    drawCylinder(ax, 0.006, 0.05, [0.30, S.conv1StopY, 0.025], [0.95 0.30 0.30], 1.0);
    drawCylinder(ax, 0.006, 0.05, [S.conv2StopX, 0.34, 0.025], [0.95 0.30 0.30], 1.0);

    % 2b. Tram quet ma vach tren Bang tai 2 (cot sau bang + dau quet nhin xuong) & thung loai mau
    sx = S.scanX;
    drawBox(ax, [0.020, 0.020, 0.152], [sx, 0.343, 0.016], 0, [0.45 0.48 0.52], 1.0);
    drawBox(ax, [0.024, 0.130, 0.012], [sx, 0.285, 0.086], 0, [0.45 0.48 0.52], 1.0);
    drawBox(ax, [0.030, 0.060, 0.018], [sx, 0.245, 0.077], 0, [0.12 0.13 0.16], 1.0);
    G.hScanLamp = drawBox(ax, [0.012, 0.012, 0.008], [sx, 0.285, 0.096], 0, [0.25 0.27 0.30], 1.0);
    line(ax, [sx sx], [0.26 0.26], [0.068 0.020], 'Color', [1.0 0.2 0.2], 'LineWidth', 1.2, 'LineStyle', ':');
    text(ax, sx, 0.34, 0.12, 'Quet ma (IN#9)', 'Color', [1 0.85 0.6], 'FontSize', 7, 'HorizontalAlignment', 'center');
    drawBox(ax, [0.100, 0.080, 0.004], [0.56, 0.42, -0.055], 0, [0.35 0.12 0.12], 1.0);
    drawBox(ax, [0.100, 0.004, 0.070], [0.56, 0.382, -0.022], 0, [0.70 0.18 0.15], 1.0);
    drawBox(ax, [0.100, 0.004, 0.070], [0.56, 0.458, -0.022], 0, [0.70 0.18 0.15], 1.0);
    drawBox(ax, [0.004, 0.080, 0.070], [0.512, 0.42, -0.022], 0, [0.70 0.18 0.15], 1.0);
    drawBox(ax, [0.004, 0.080, 0.070], [0.608, 0.42, -0.022], 0, [0.70 0.18 0.15], 1.0);
    binXY = [0.535 0.405; 0.580 0.410; 0.545 0.437; 0.585 0.437];
    G.hBinSamples = gobjects(1, size(binXY, 1));
    for m = 1:size(binXY, 1)
        G.hBinSamples(m) = hgtransform('Parent', ax, 'Matrix', ...
            trvec2tform_local([binXY(m, :), -0.035]) * rotz_tform(0.7 * m) * rotx_tform(pi/2));
        drawCylinder(G.hBinSamples(m), 0.018, 0.036, [0, 0, 0], [0.95 0.75 0.15], 1.0);
        set(G.hBinSamples(m), 'Visible', 'off');
    end
    G.hBinText = text(ax, 0.56, 0.42, 0.06, 'Thung loai (0)', 'Color', [1 0.6 0.55], 'FontSize', 7, 'HorizontalAlignment', 'center');

    % 3. Dia xoay Truc A (EXTA)
    G.hRotary = hgtransform('Parent', ax);
    drawCylinder(G.hRotary, 0.085, 0.05, [0, 0, 0], [0.82 0.84 0.88], 1.0);
    drawBox(G.hRotary, [0.15, 0.012, 0.004], [0, 0, 0.026], 0, [0.90 0.35 0.10], 1.0);
    drawBox(G.hRotary, [0.012, 0.15, 0.004], [0, 0, 0.026], 0, [0.15 0.45 0.85], 1.0);
    % Vong muc tieu dat mau (toa do cuc bo (0, -70) mm -> sau +90 deg toi diem gap cua R2)
    thR = linspace(0, 2*pi, 40);
    line('Parent', G.hRotary, 'XData', 0.020 * cos(thR), 'YData', -0.070 + 0.020 * sin(thR), ...
        'ZData', 0.0285 * ones(size(thR)), 'Color', [1.0 0.85 0.10], 'LineWidth', 2.0);

    % 4a. Khay mau 6 vi tri (di chuyen duoc: robot hut tay cam cam khay) - ve trong he khay
    rg = rackGeom();
    G.hRack = hgtransform('Parent', ax, 'Matrix', S.rack.T);
    drawBox(G.hRack, rg.size, [0, 0, rg.size(3) / 2], 0, [0.18 0.48 0.82], 1.0);
    G.hRackSamples = gobjects(1, 6);
    for idx = 1:6
        p = rackSlotLocal(idx);
        drawCylinder(G.hRack, 0.014, 0.010, [p(1), p(2), 0.0375], [0.10 0.22 0.40], 1.0);
        G.hRackSamples(idx) = drawCylinder(G.hRack, 0.012, 0.042, p, [0.95 0.28 0.32], 1.0);
        set(G.hRackSamples(idx), 'Visible', 'off');
    end
    hc = (rg.handleMin + rg.handleMax) / 2;
    hs = rg.handleMax - rg.handleMin;
    for sx = [-1, 1]
        drawBox(G.hRack, [0.010, hs(2), hs(3) - 0.010], [sx * (hs(1) / 2 - 0.005), hc(2), hc(3) - 0.005], 0, [0.95 0.55 0.15], 1.0);
    end
    drawBox(G.hRack, [hs(1), hs(2), 0.010], [hc(1), hc(2), rg.handleMax(3) - 0.005], 0, [0.95 0.55 0.15], 1.0);
    drawBox(G.hRack, [2 * rg.gripHalfLen, 0.006, 0.001], [rg.gripLocal(1), rg.gripLocal(2), rg.gripLocal(3) + 0.0005], 0, [1.0 0.90 0.20], 1.0);

    % 4b. May phan tich + ngan keo nhan khay (keo vao +X)
    drawBox(ax, [0.20, 0.345, 0.26], [0.99, 0.2175, 0.07], 0, [0.90 0.92 0.95], 1.0);
    drawBox(ax, [0.02, 0.16, 0.12], [0.888, 0.26, 0.02], 0, [0.15 0.20 0.25], 1.0);
    drawBox(ax, [0.004, 0.15, 0.05], [0.8885, rg.drawerXY(2), -0.032], 0, [0.06 0.07 0.09], 1.0);
    G.hAnalyzerScreen = drawBox(ax, [0.01, 0.14, 0.08], [0.888, 0.26, 0.13], 0, [0.10 0.65 0.85], 1.0);
    G.hDrawer = hgtransform('Parent', ax);
    drawBox(G.hDrawer, [0.170, 0.130, 0.010], [0.793, 0.115, -0.052], 0, [0.55 0.58 0.62], 1.0);
    drawBox(G.hDrawer, [0.008, 0.140, 0.044], [0.704, 0.115, -0.035], 0, [0.85 0.87 0.90], 1.0);
    drawBox(G.hDrawer, [0.006, 0.050, 0.008], [0.698, 0.115, -0.030], 0, [0.25 0.27 0.30], 1.0);

    % 4c. Tu dieu khien YRC1000micro
    drawBox(ax, [0.22, 0.18, 0.24], [-0.12, -0.36, 0.06], 0, [0.12 0.28 0.68], 1.0);
    drawBox(ax, [0.01, 0.14, 0.18], [-0.008, -0.36, 0.06], 0, [0.22 0.24 0.28], 1.0);

    % 4d. Den thap 3 tang
    drawCylinder(ax, 0.012, 0.26, [-0.14, 0.36, 0.07], [0.75 0.75 0.78], 1.0);
    G.hLightGreen = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.22], [0.1 0.95 0.3], 1.0);
    G.hLightYel   = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.265], [0.3 0.25 0.05], 1.0);
    G.hLightRed   = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.31], [0.3 0.08 0.08], 1.0);

    % 4e. Vach kinh an toan
    G.hSafetyGlass = hggroup('Parent', ax);
    drawBox(G.hSafetyGlass, [1.36, 0.01, 0.44], [0.42,  0.50, 0.16], 0, [0.65 0.88 0.98], 0.14);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [-0.26, -0.02, 0.16], 0, [0.65 0.88 0.98], 0.14);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [1.10, -0.02, 0.16], 0, [0.65 0.88 0.98], 0.14);

    % 4f. Vung giao thoa (Cube Interference) quanh Truc A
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

    % 5. Phoi mau di dong
    G.hSample = hgtransform('Parent', ax);
    drawCylinder(G.hSample, 0.018, 0.036, [0, 0, 0], [0.95 0.75 0.15], 1.0);
    drawCylinder(G.hSample, 0.012, 0.012, [0, 0, 0.022], [0.92 0.20 0.25], 1.0);
    hLab = drawCylinder(G.hSample, 0.0185, 0.014, [0, 0, 0.002], [0.96 0.96 0.96], 1.0);   % nhan ma vach
    G.hSampleLabel = [hLab; G.hSample.Children(1)];

    % 6. Mesh STL MotoMINI cho R1 & R2
    stlFiles = {'base_link.stl', 'link_1_s.stl', 'link_2_l.stl', 'link_3_u.stl', ...
                'link_4_r.stl', 'link_5_b.stl', 'link_6_t.stl'};
    G.hLinkR1 = gobjects(1, 7);
    G.hLinkR2 = gobjects(1, 7);
    colorR1 = [33/255, 58/255, 205/255];
    colorR2 = [25/255, 110/255, 220/255];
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
                'FaceColor', c1, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'SpecularStrength', 0.4);
            patch('Parent', G.hLinkR2(k), 'Faces', TR.ConnectivityList, 'Vertices', TR.Points, ...
                'FaceColor', c2, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'SpecularStrength', 0.4);
        end
    end
    drawCylinder(G.hLinkR1(7), 0.012, 0.050, [0, 0, -0.065], [0.22 0.22 0.25], 1.0);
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

    text(ax, 0.0,  0.0,  0.37, 'ROBOT 1 (R1)', 'Color', [0.5 0.85 1], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, 0.58, 0.14, 0.37, 'ROBOT 2 (R2)', 'Color', [1 0.75 0.4], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, 0.22, 0.26, 0.06, 'Truc A (EXTA)', 'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.78, -0.02, 0.06, 'Khay Mau Lab', 'Color', [0.6 0.9 1], 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.99, 0.26, 0.23, 'May Phan Tich', 'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.30, S.conv1StopY, 0.07, 'IN#1', 'Color', [1 0.6 0.6], 'FontSize', 7, 'HorizontalAlignment', 'center');
    text(ax, S.conv2StopX, 0.34, 0.07, 'IN#5', 'Color', [1 0.6 0.6], 'FontSize', 7, 'HorizontalAlignment', 'center');

    % 8. Vet TCP, duong day diem (path preview) & diem con tro
    G.hTrailR1 = plot3(ax, nan, nan, nan, '-', 'Color', [0.2 1.0 0.5], 'LineWidth', 1.8);
    G.hTrailR2 = plot3(ax, nan, nan, nan, '-', 'Color', [1.0 0.65 0.2], 'LineWidth', 1.8);
    G.hPathR1 = plot3(ax, nan, nan, nan, '--o', 'Color', [0.35 0.85 1.0], 'LineWidth', 1.0, ...
        'MarkerSize', 4, 'MarkerFaceColor', [0.35 0.85 1.0]);
    G.hPathR2 = plot3(ax, nan, nan, nan, '--o', 'Color', [1.0 0.85 0.35], 'LineWidth', 1.0, ...
        'MarkerSize', 4, 'MarkerFaceColor', [1.0 0.85 0.35]);
    G.hCursorPt = plot3(ax, nan, nan, nan, 'p', 'MarkerSize', 16, ...
        'MarkerFaceColor', [1.0 1.0 0.2], 'MarkerEdgeColor', [0.2 0.2 0.2]);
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
        'EdgeColor', [0.15 0.18 0.22], 'EdgeAlpha', alphaVal * 0.5, ...
        'FaceLighting', 'gouraud');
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
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, 'EdgeColor', 'none', 'FaceLighting', 'gouraud');
    patch('Parent', parent, 'Vertices', V(nSides+1:2*nSides, :), 'Faces', 1:nSides, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, 'EdgeColor', 'none', 'FaceLighting', 'gouraud');
end

function drawCoordFrame(parent, T, len, labelStr)
    p = T(1:3, 4);
    R = T(1:3, 1:3);
    px = p + R(:,1)*len;
    py = p + R(:,2)*len;
    pz = p + R(:,3)*len;
    line('Parent', parent, 'XData', [p(1) px(1)], 'YData', [p(2) px(2)], 'ZData', [p(3) px(3)], 'Color', [1 0.25 0.25], 'LineWidth', 2.2);
    line('Parent', parent, 'XData', [p(1) py(1)], 'YData', [p(2) py(2)], 'ZData', [p(3) py(3)], 'Color', [0.25 1 0.25], 'LineWidth', 2.2);
    line('Parent', parent, 'XData', [p(1) pz(1)], 'YData', [p(2) pz(2)], 'ZData', [p(3) pz(3)], 'Color', [0.35 0.65 1], 'LineWidth', 2.2);
    if ~isempty(labelStr)
        text('Parent', parent, 'Position', (p + R(:,3)*(len*1.15))', 'String', labelStr, ...
            'Color', [1 0.95 0.55], 'FontSize', 7.5, 'FontWeight', 'bold');
    end
end
