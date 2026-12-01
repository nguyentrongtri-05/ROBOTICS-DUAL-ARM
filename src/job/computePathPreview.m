function computePathPreview(app)
    n = numel(app.S.prog.lines);
    app.S.pathPts = nan(n, 3);
    app.S.pathRob = zeros(n, 1);
    rob = app.S.viewCab;
    frame = 'WORLD';
    shiftOn = false;
    shiftVec = [0; 0; 0];
    lastT = cell(1, 2);
    for r = 1:2
        [~, lastT{r}] = fkR(app, r, app.S.qDeg(r, :));
    end
    for k = 1:n
        u = upper(app.S.prog.lines{k});
        t = regexp(u, '^(?:SETROBOT|ROBOT)\s+([12])\s*$', 'tokens', 'once');
        if ~isempty(t)
            rob = str2double(t{1});
            continue;
        end
        if startsWith(u, 'UF#(1)') || startsWith(u, 'FRAME USER'), frame = 'USER1'; continue; end
        if startsWith(u, 'UF#(0)') || startsWith(u, 'FRAME WORLD') || startsWith(u, 'FRAME BASE'), frame = 'WORLD'; continue; end
        if startsWith(u, 'SFTOFF'), shiftOn = false; continue; end
        if startsWith(u, 'SFTON')
            [shiftVec, okS] = getShiftVector(app, u, app.S.prog);
            shiftOn = okS;
            continue;
        end
        if isempty(regexp(u, '^(MOVJ|MOVL|MOVC|IMOV)\s', 'once')) || contains(u, 'EXTA')
            continue;
        end
        try
            if startsWith(u, 'IMOV')
                T = imovTarget(app, u, frame, lastT{rob}, app.S.prog);
            else
                [kind, val] = parseMotionTarget(app, u, rob, frame, app.S.prog);
                switch kind
                    case 'joint'
                        [~, T] = fkR(app, rob, val);
                    case 'pose'
                        T = val;
                    otherwise
                        continue;
                end
                if shiftOn
                    T(1:3, 4) = T(1:3, 4) + shiftVec;
                end
            end
            app.S.pathPts(k, :) = T(1:3, 4)';
            app.S.pathRob(k) = rob;
            lastT{rob} = T;
        catch
        end
    end
end
