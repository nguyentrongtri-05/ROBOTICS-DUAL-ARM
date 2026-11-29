function T_goal = imovTarget(app, u, frame, T_cur, prog)
    d = zeros(1, 6);
    tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
    if ~isempty(tokP) && (isKey(prog.posP, tokP{1}) || isKey(app.S.posVarsP, tokP{1}))
        if isKey(prog.posP, tokP{1}), vals = prog.posP(tokP{1}); else, vals = app.S.posVarsP(tokP{1}); end
        d(1:3) = vals(1:3);
    else
        keysXYZ = {'X', 'Y', 'Z', 'RX', 'RY', 'RZ'};
        for k = 1:6
            d(k) = parseNumParam(u, keysXYZ{k}, 0);
        end
    end
    dp = d(1:3)' / 1000;
    dRm = rpy2rotm_local(deg2rad(d(4)), deg2rad(d(5)), deg2rad(d(6)));
    T_goal = T_cur;
    if ~isempty(regexp(u, '\<TF\>', 'once'))
        T_goal = T_cur * [dRm, dp; 0 0 0 1];
    elseif strcmp(frame, 'USER1') || contains(u, 'UF#(1)')
        Ru = app.S.T_world_user1(1:3, 1:3);
        T_goal(1:3, 4) = T_cur(1:3, 4) + Ru * dp;
        T_goal(1:3, 1:3) = (Ru * dRm * Ru') * T_cur(1:3, 1:3);
    else
        T_goal(1:3, 4) = T_cur(1:3, 4) + dp;
        T_goal(1:3, 1:3) = dRm * T_cur(1:3, 1:3);
    end
end
