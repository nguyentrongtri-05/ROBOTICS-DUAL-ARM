function tryPickSample(app, rIdx, T_tcp)
    % Hut phoi mau gan dau hut nhat (trong cac phoi dang nam tren bang tai / Truc A / ban)
    cand = find(ismember({app.S.smp.state}, {'conv1', 'conv2', 'rotary', 'push', 'free'}));
    if isempty(cand)
        showStatus(app, sprintf('[DOUT OT#(%d) ON] R%d bat hut - khong co mau de hut.', rIdx, rIdx), 'ok');
        return;
    end
    pTcp = T_tcp(1:3, 4)';
    zT = T_tcp(1:3, 3)';
    d = arrayfun(@(k) norm(pTcp - app.S.smp(k).pos - [0 0 0.028]), cand);
    [~, j] = min(d);
    k = cand(j);
    c = app.S.smp(k).pos;
    capTop = c(3) + 0.028;
    dxy = norm(pTcp(1:2) - c(1:2));
    dz = pTcp(3) - capTop;
    tilt = acosd(max(min(-zT(3), 1), -1));
    if dxy <= 0.006 && dz >= -0.004 && dz <= 0.005 && tilt <= 15
        app.S.smp(k).state = sprintf('r%d_grip', rIdx);
        off = inv_tform(T_tcp) * [c(:); 1];
        app.S.smp(k).grip = off(1:3)';
        showStatus(app, sprintf('[HUT OK] R%d hut mau #%d: lech XY %.1f mm, Z %+.1f mm, nghieng %.1f deg.', ...
            rIdx, app.S.smp(k).no, dxy * 1000, dz * 1000, tilt), 'ok');
    else
        showStatus(app, sprintf('[HUT TRUOT] R%d: lech XY %.1f mm (<=6), Z %+.1f mm (-4..+5), nghieng %.0f deg -> khong hut duoc!', ...
            rIdx, dxy * 1000, dz * 1000, tilt), 'warn');
    end
end
