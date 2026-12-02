function handled = tryPickRack(app, rIdx, T_tcp)
    % Hut khay (A1/A2/B1/B2) qua tay cam. handled = false neu dau hut khong o gan tay cam khay nao
    % (de logic hut phoi mau xu ly tiep).
    handled = false;
    g = rackGeom();
    best = inf; ri = 0; pBest = [];
    for r = 1:numel(app.S.racks)
        rk = app.S.racks(r);
        if ~any(strcmp(rk.state, {'fill', 'out', 'drawer', 'free'})), continue; end
        if strcmp(rk.state, 'drawer') && app.S.an(g.st(rk.st).side).pos > 0, continue; end
        pL = inv_tform(rk.T) * [T_tcp(1:3, 4); 1];
        dAlong = abs(pL(1) - g.gripLocal(1));
        dAcross = pL(2) - g.gripLocal(2);
        dz = pL(3) - g.gripLocal(3);
        if dAlong > g.gripHalfLen + 0.03 || abs(dAcross) > 0.03 || abs(dz) > 0.03, continue; end
        d = norm([max(dAlong - g.gripHalfLen, 0), dAcross, dz]);
        if d < best
            best = d; ri = r; pBest = [dAlong, dAcross, dz];
        end
    end
    if ri == 0, return; end
    handled = true;
    rk = app.S.racks(ri);
    dAlong = pBest(1); dAcross = pBest(2); dz = pBest(3);
    zT = T_tcp(1:3, 3)';
    tilt = acosd(max(min(-zT(3), 1), -1));
    if dAlong <= g.gripHalfLen && abs(dAcross) <= 0.005 && dz >= -0.004 && dz <= 0.005 && tilt <= 15
        app.S.racks(ri).state = sprintf('r%d_grip', rIdx);
        app.S.racks(ri).st = 0;
        app.S.racks(ri).gripT = inv_tform(T_tcp) * rk.T;
        showStatus(app, sprintf('[HUT KHAY OK] R%d hut tay cam khay %s (%d mau): lech ngang %.1f mm, Z %+.1f mm.', ...
            rIdx, rk.name, nnz(rk.slots), dAcross * 1000, dz * 1000), 'ok');
    else
        showStatus(app, sprintf(['[HUT KHAY TRUOT] R%d (khay %s): lech doc tay cam %.0f mm (<=40), ngang %.1f mm (<=5), ', ...
            'Z %+.1f mm (-4..+5), nghieng %.0f deg -> khong hut duoc!'], ...
            rIdx, rk.name, dAlong * 1000, dAcross * 1000, dz * 1000, tilt), 'warn');
    end
end
