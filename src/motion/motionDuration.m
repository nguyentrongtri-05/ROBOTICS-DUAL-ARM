function T = motionDuration(app, linType, u, q0, q1, rIdx, arcMid)
    if strcmp(linType, 'MOVJ')
        vj = min(max(parseNumParam(u, 'VJ', 25), 0.1), 100);
        T = max(abs(q1 - q0) ./ (app.S.jointMaxSpd * vj / 100));
    else
        v = parseNumParam(u, 'V', 100);
        if strcmp(app.S.mode, 'TEACH')
            v = min(v, 250);
        end
        v = max(v, 1);
        [~, T0] = fkR(app, rIdx, q0);
        [~, T1] = fkR(app, rIdx, q1);
        if isempty(arcMid)
            dist = norm(T1(1:3, 4) - T0(1:3, 4));
        else
            dist = norm(arcMid - T0(1:3, 4)) + norm(T1(1:3, 4) - arcMid);
        end
        ang = norm(rotm2axangVec_local(T0(1:3, 1:3)' * T1(1:3, 1:3)));
        T = max(dist * 1000 / v, rad2deg(ang) / 180);
    end
    T = max(T / speedFactor(app), 0.15);
end
