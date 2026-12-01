function moved = stepPusher(app, dt)
% STEPPUSHER  Xi lanh day mau (OT#8 ON = day ra, OFF = thu ve) trong khoang thoi gian dt (s).
%   Mau tren Truc A nam truoc dau day (Truc A o 90 deg) bi day theo +X sang dau Bang tai 2;
%   day het hanh trinh (pusherGeom().tStroke) -> mau chuyen sang 'conv2'.
%   Dau BT2 chua du cho -> xi lanh dung lai khi cham mau, mau van nam tren Truc A (IN#4 ON)
%   cho toi khi bang tai keo mau phia truoc di.
    g = pusherGeom();
    p = app.S.pusher;
    goal = double(app.S.out(8));
    moved = false;
    if p.ext == goal, return; end
    e1 = p.ext + sign(goal - p.ext) * min(dt / g.tStroke, abs(goal - p.ext));
    tipPrev = g.tip0 + p.ext * g.stroke;
    tip = g.tip0 + e1 * g.stroke;
    st = {app.S.smp.state};
    if goal > p.ext
        k = find(strcmp(st, 'push'), 1);
        if isempty(k)
            for kk = find(strcmp(st, 'rotary'))
                c = app.S.smp(kk).pos;
                if abs(c(2) - g.y) <= 0.010 && c(1) - g.r >= tipPrev - 0.002 && c(1) - g.r <= tip
                    k = kk;
                    break;
                end
            end
        end
        if ~isempty(k)
            x0 = app.S.smp(k).pos(1);
            xs = arrayfun(@(m) app.S.smp(m).pos(1), find(strcmp(st, 'conv2')));
            xBlock = min([xs(xs > x0) - app.S.convGap, inf]);
            if strcmp(st{k}, 'rotary') && xBlock < g.xOut
                % Dau BT2 chua du cho: dung lai khi vua cham mau, mau van tren Truc A
                e1 = max(min((x0 - g.r - g.tip0) / g.stroke, e1), p.ext);
                if ~p.stall
                    showStatus(app, '[XI LANH] Dau Bang tai 2 dang co mau - xi lanh dung lai, mau van tren Truc A.', 'warn');
                    p.stall = true;
                end
            else
                xNew = max(min(tip + g.r, xBlock), x0);
                e1 = (xNew - g.r - g.tip0) / g.stroke;
                app.S.smp(k).pos = [xNew, g.y, g.z];
                if xNew >= g.xOut - 1e-9
                    app.S.smp(k).pos(1) = g.xOut;
                    app.S.smp(k).state = 'conv2';
                    showStatus(app, sprintf('[XI LANH] Day mau #%d tu Truc A sang Bang tai 2.', app.S.smp(k).no), 'ok');
                else
                    app.S.smp(k).state = 'push';
                end
            end
        end
    else
        p.stall = false;
        for k = find(strcmp(st, 'push'))
            if app.S.smp(k).pos(1) >= g.xBelt
                app.S.smp(k).state = 'conv2';   % phan lon da nam tren bang tai: bang tai keo di
            elseif abs(app.S.smp(k).pos(1) - g.r - tipPrev) < 1e-6   % chi bao 1 lan, luc bat dau thu ve
                showStatus(app, sprintf('[XI LANH] OT#8 tat khi chua day het hanh trinh (can giu ON >= %.2f s).', ...
                    g.tStroke), 'warn');
            end
        end
    end
    p.ext = e1;
    app.S.pusher = p;
    moved = true;
end
