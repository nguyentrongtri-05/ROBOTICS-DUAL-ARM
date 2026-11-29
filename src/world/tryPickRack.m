function handled = tryPickRack(app, rIdx, T_tcp)
    % Hut khay qua tay cam. handled = false neu dau hut khong o gan tay cam
    % (de logic hut phoi mau xu ly tiep).
    handled = false;
    if ~any(strcmp(app.S.rack.state, {'station', 'drawer', 'free'})), return; end
    if strcmp(app.S.rack.state, 'drawer') && app.S.an.pos > 0, return; end
    g = rackGeom();
    pL = inv_tform(app.S.rack.T) * [T_tcp(1:3, 4); 1];
    dAlong = abs(pL(1) - g.gripLocal(1));
    dAcross = pL(2) - g.gripLocal(2);
    dz = pL(3) - g.gripLocal(3);
    if dAlong > g.gripHalfLen + 0.03 || abs(dAcross) > 0.03 || abs(dz) > 0.03, return; end
    handled = true;
    zT = T_tcp(1:3, 3)';
    tilt = acosd(max(min(-zT(3), 1), -1));
    if dAlong <= g.gripHalfLen && abs(dAcross) <= 0.005 && dz >= -0.004 && dz <= 0.005 && tilt <= 15
        app.S.rack.state = sprintf('r%d_grip', rIdx);
        app.S.rack.gripT = inv_tform(T_tcp) * app.S.rack.T;
        showStatus(app, sprintf('[HUT KHAY OK] R%d hut tay cam khay (%d mau): lech ngang %.1f mm, Z %+.1f mm.', ...
            rIdx, nnz(app.S.rackSlots), dAcross * 1000, dz * 1000), 'ok');
    else
        showStatus(app, sprintf(['[HUT KHAY TRUOT] R%d: lech doc tay cam %.0f mm (<=40), ngang %.1f mm (<=5), ', ...
            'Z %+.1f mm (-4..+5), nghieng %.0f deg -> khong hut duoc!'], ...
            rIdx, dAlong * 1000, dAcross * 1000, dz * 1000, tilt), 'warn');
    end
end
