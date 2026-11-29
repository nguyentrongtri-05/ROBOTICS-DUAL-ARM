function [kind, val] = parseMotionTarget(app, u, rob, frame, prog)
    useUser = strcmp(frame, 'USER1') || contains(u, 'UF#(1)');
    tokC = regexp(u, '\<(C\d+)\>', 'tokens', 'once');
    if ~isempty(tokC)
        if isKey(prog.posC, tokC{1})
            kind = 'joint';
            val = prog.posC(tokC{1});
        else
            kind = 'undef';
            val = tokC{1};
        end
        return;
    end
    tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
    if ~isempty(tokP)
        if isKey(prog.posP, tokP{1})
            vals = prog.posP(tokP{1});
        elseif isKey(app.S.posVarsP, tokP{1})
            vals = app.S.posVarsP(tokP{1});
        else
            kind = 'undef';
            val = tokP{1};
            return;
        end
        kind = 'pose';
        val = poseFromVals(app, vals, useUser);
        return;
    end
    if ~isempty(regexp(u, '\<[XYZ]\s*=', 'once'))
        [~, Tc] = fkR(app, rob, app.S.qDeg(rob, :));
        if useUser
            Tc = inv_tform(app.S.T_world_user1) * Tc;
        end
        cur = [Tc(1:3, 4)' * 1000, rad2deg(rotm2rpy_local(Tc(1:3, 1:3)))];
        keysXYZ = {'X', 'Y', 'Z', 'RX', 'RY', 'RZ'};
        vals = cur;
        for k = 1:6
            vals(k) = parseNumParam(u, keysXYZ{k}, cur(k));
        end
        kind = 'pose';
        val = poseFromVals(app, vals, useUser);
        return;
    end
    if ~isempty(regexp(u, '\<(J1|S)\s*=', 'once'))
        qc = app.S.qDeg(rob, :);
        alt = {'S', 'L', 'U', 'R', 'B', 'T'};
        val = qc;
        for k = 1:6
            val(k) = parseNumParam(u, sprintf('J%d', k), parseNumParam(u, alt{k}, qc(k)));
        end
        kind = 'joint';
        return;
    end
    kind = 'none';
    val = [];
end
