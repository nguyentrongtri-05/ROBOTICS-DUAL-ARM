function updateKinPanel(app)
% UPDATEKINPANEL  Cap nhat bang DONG HOC (FK / IK / Jacobi / diem ky di) cho robot dang chon.
    if ~app.S.kinPanelVisible || ~isfield(app.UI, 'pKin') || ~isvalid(app.UI.pKin), return; end
    rIdx = app.S.activeRobot;
    q = app.S.qDeg(rIdx, :);
    [~, Ttcp] = fkR(app, rIdx, q);
    [J, info] = jacobianR(app, rIdx, q);
    si = singularityInfo(J, info);
    [T_ref, tag] = kinFrame(app);
    Td = inv_tform(T_ref) * Ttcp;
    p = Td(1:3, 4) * 1000;
    rpy = reshape(rad2deg(rotm2rpy_local(Td(1:3, 1:3))), 1, 3);

    setIfChanged(app.UI.pKin, 'Title', sprintf(' DONG HOC R%d ', rIdx));
    setIfChanged(app.UI.lblKinFrame, 'String', sprintf('Robot R%d  |  he toa do hien thi: %s  |  F3: dong bang', rIdx, tag));

    % ---------- DH ----------
    P = dhParamsMotoMINI();
    toolMM = app.S.toolOffsetMM(:)';
    [Tdh, A, th] = fkDH(q, getRobotBaseTform(app, rIdx), toolMM);
    D = cell(6, 5);
    for i = 1:6
        D(i, :) = {cl(th(i), 2), thetaExpr(P.sgn(i), P.offDeg(i), i), P.dMM(i), P.aMM(i), P.alphaDeg(i)};
    end
    setIfChanged(app.UI.tblKinDH, 'Data', D);
    eDH = norm(Tdh(1:3, 4) - Ttcp(1:3, 4)) * 1000;
    setIfChanged(app.UI.txtKinDH, 'String', {
        sprintf('T_TCP = Tbase . A1 ... A6 . Ttool,  Ttool = T(%.0f, %.0f, %.0f) mm (TOOL)', toolMM)
        sprintf('Kiem tra: |FK theo DH - FK mo phong| = %.1e mm', eDH)
        'theta lech q vi goc 0 cua Yaskawa (URDF) khac goc 0 DH; dau "-": khop quay nguoc z(i-1).'});
    sel = app.UI.popKinA.Value;
    if sel <= 6
        M = A{sel};
    else
        M = eye(4);
        for i = 1:6, M = M * A{i}; end
    end
    setIfChanged(app.UI.tblKinA, 'Data', [cl(M(:, 1:3), 4), cl([M(1:3, 4) * 1000; 1], 2)]);

    % ---------- FK ----------
    setIfChanged(app.UI.tblKinQ, 'Data', cl(q, 2));
    setIfChanged(app.UI.lblKinT, 'String', sprintf('Ma tran bien doi T_%s_TCP  (R 3x3 | p mm)', tag));
    Tm = [Td(1:3, 1:3), p; 0 0 0 1];
    setIfChanged(app.UI.tblKinT, 'Data', [cl(Tm(:, 1:3), 4), cl(Tm(:, 4), 2)]);
    setIfChanged(app.UI.lblKinP, 'String', sprintf('Vi tri (mm) / huong (deg) TCP - he %s', tag));
    setIfChanged(app.UI.tblKinP, 'Data', cl([p', rpy], 2));

    % ---------- IK ----------
    setIfChanged(app.UI.lblKinIKHd, 'String', sprintf('Diem dich (he %s) - nhap roi bam GIAI IK', tag));
    ik = app.S.kinIK;
    if isempty(ik.ok) || ik.rIdx ~= rIdx
        setIfChanged(app.UI.tblKinIK, 'Data', []);
        ikTxt = {'IK (T -> q): giai so bang Gauss-Newton tat dan (damped least squares) tren Jacobi,'
            'xuat phat tu tu the hien tai (seed), co kep gioi han khop.'
            ''
            'Cung 1 diem dich co the co nhieu nghiem q (vd. tay tren / tay duoi, lat co tay);'
            'IK chon nghiem gan tu the hien tai nhat.'};
    elseif ~ik.ok
        setIfChanged(app.UI.tblKinIK, 'Data', []);
        ikTxt = {sprintf('R%d: KHONG CO NGHIEM.', rIdx)
            'Diem dich nam ngoai tam voi, hoac can goc vuot gioi han khop.'};
    else
        setIfChanged(app.UI.tblKinIK, 'Data', cl(ik.q, 2));
        [~, Tchk] = fkR(app, rIdx, ik.q);
        ePos = norm(Tchk(1:3, 4) - ik.T(1:3, 4)) * 1000;
        eRot = rad2deg(norm(rotm2axangVec_local(ik.T(1:3, 1:3) * Tchk(1:3, 1:3)')));
        [Jq, infoQ] = jacobianR(app, rIdx, ik.q);
        siQ = singularityInfo(Jq, infoQ);
        [dqMax, jMax] = max(abs(ik.q - q));
        jNames = 'SLURBT';
        singTxt = 'xa diem ky di';
        if siQ.level > 0, singTxt = sprintf('GAN DIEM KY DI %s', siQ.kind); end
        ikTxt = {sprintf('Kiem tra lai FK(q):  sai so vi tri %.3f mm,  huong %.3f deg', ePos, eRot)
            sprintf('So voi tu the hien tai:  max |dq| = %.1f deg (khop %c)', dqMax, jNames(jMax))
            sprintf('Tai nghiem:  %s', singTxt)
            ''
            'DI TOI (MOVJ): dua robot toi nghiem nay (che do TEACH).'};
    end
    setIfChanged(app.UI.txtKinIK, 'String', ikTxt);

    % ---------- Jacobi ----------
    setIfChanged(app.UI.tblKinJ, 'Data', cl([J(1:3, :) * 1000; J(4:6, :)], 2));
    setIfChanged(app.UI.txtKinJ, 'String', {
        'Hang vx vy vz: van toc dai TCP (mm/rad);  hang wx wy wz: van toc goc (rad/rad).'
        'Cot i = anh huong cua khop i:  v_i = z_i x (p_TCP - p_i),  w_i = z_i.'
        ''
        sprintf('det(J) = %+.3e        w = sqrt(det(J.J'')) = %.3e', si.det, si.manip)
        sprintf('cond(J) = %.1f           sigma_min = %.4f', si.cond, si.sigmaMin)
        'det(J) -> 0 (cond -> vo cung): robot tien toi diem ky di.'});

    % ---------- Ky di ----------
    S = {sprintf('%.3f', si.wrist), sprintf('B %.1f', q(5)), 'B = 90', '< 0.26'
         sprintf('%.3f', si.elbow), sprintf('U %.1f', q(3)), 'U = 90', '< 0.26'
         sprintf('%.1f mm', si.shoulderMM), sprintf('S %.1f', q(1)), 'd = 0', '< 40 mm'};
    setIfChanged(app.UI.tblKinS, 'Data', S);
    lv = [lvl(si.wrist, 0.26, 0.087); lvl(si.elbow, 0.26, 0.087); lvl(si.shoulderMM, 40, 15)];
    cRow = [0.07 0.20 0.11; 0.40 0.32 0.05; 0.45 0.10 0.08];
    setIfChanged(app.UI.tblKinS, 'BackgroundColor', cRow(lv + 1, :));
    switch si.level
        case 0
            msg = 'BINH THUONG  -  xa diem ky di';
            bg = [0.10 0.45 0.20];
        case 1
            msg = sprintf('GAN KY DI %s: MOVL de bao AL3003 - nen dung MOVJ', si.kind);
            bg = [0.70 0.55 0.05];
        otherwise
            msg = sprintf('KY DI %s: MOVL se bao AL3003 - dung MOVJ', si.kind);
            bg = [0.75 0.15 0.12];
    end
    setIfChanged(app.UI.lblKinSing, 'String', msg);
    setIfChanged(app.UI.lblKinSing, 'BackgroundColor', bg);
end

function s = thetaExpr(sg, off, i)
    if sg > 0, s = sprintf('q%d', i); else, s = sprintf('-q%d', i); end
    if off > 0
        s = sprintf('%s + %d', s, off);
    elseif off < 0
        s = sprintf('%s - %d', s, -off);
    end
end

function M = cl(M, nd)
% Lam tron de hien thi (bo -0 va nhieu so cuc nho)
    M = round(M, nd);
    M(M == 0) = 0;
end

function n = lvl(v, warnV, danV)
    n = double(v < warnV) + double(v < danV);
end
