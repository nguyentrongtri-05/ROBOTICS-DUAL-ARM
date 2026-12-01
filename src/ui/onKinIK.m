function onKinIK(app, action)
% ONKINIK  Nut trong tab IK cua bang DONG HOC.
%   'tcp'   : dien toa do TCP hien tai vao 6 o nhap
%   'solve' : giai IK cho toa do trong 6 o nhap (seed = tu the hien tai)
%   'go'    : dua robot toi nghiem IK bang MOVJ (TEACH)
    rIdx = app.S.activeRobot;
    [T_ref, tag, useUser] = kinFrame(app);
    switch action
        case 'tcp'
            [~, Ttcp] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
            Td = inv_tform(T_ref) * Ttcp;
            vals = [Td(1:3, 4)' * 1000, reshape(rad2deg(rotm2rpy_local(Td(1:3, 1:3))), 1, 3)];
            for k = 1:6
                app.UI.edtKinVal(k).String = sprintf('%.1f', vals(k));
            end
        case 'solve'
            vals = zeros(1, 6);
            for k = 1:6
                v = str2double(strrep(app.UI.edtKinVal(k).String, ',', '.'));
                if ~isfinite(v)
                    showStatus(app, '[IK] Moi o phai la 1 so: X Y Z (mm), Rx Ry Rz (deg).', 'warn', false);
                    return;
                end
                vals(k) = v;
            end
            T = poseFromVals(app, vals, useUser);
            [qSol, ok] = ikR(app, rIdx, T, app.S.qDeg(rIdx, :));
            app.S.kinIK = struct('ok', ok, 'q', qSol, 'T', T, 'rIdx', rIdx);
            if ok
                showStatus(app, sprintf('[IK] R%d: co nghiem cho diem (%s) %s', rIdx, tag, ...
                    sprintf('%.1f ', vals)), 'ok', false);
            else
                showStatus(app, sprintf('[IK] R%d: khong co nghiem - ngoai tam voi / gioi han khop.', rIdx), 'warn', false);
            end
        case 'go'
            ik = app.S.kinIK;
            if isempty(ik.ok) || ~ik.ok || ik.rIdx ~= rIdx
                showStatus(app, '[IK] Chua co nghiem IK cho robot nay - bam GIAI IK truoc.', 'warn', false);
                return;
            end
            if ~canJog(app), return; end
            res = runTeachMove(app, rIdx, ik.q, 'MOVJ', 50);
            if strcmp(res, 'next')
                showStatus(app, sprintf('[IK] R%d da toi nghiem IK (MOVJ).', rIdx), 'ok');
            end
    end
    updateKinPanel(app);
end
