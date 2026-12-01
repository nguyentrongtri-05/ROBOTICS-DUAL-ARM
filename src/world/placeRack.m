function placeRack(app, rIdx, T_tcp)
    % Nha khay robot rIdx dang hut: dat dung tram nap / tram B / ngan keo (lech XY <= 6 mm, xoay <= 5 deg,
    % tha <= 8 mm) thi khay khop vao vi tri; neu khong, khay nam tu do tai cho tha.
    ri = rackHeldBy(app, rIdx);
    if ri == 0, return; end
    g = rackGeom();
    rk = app.S.racks(ri);
    T = T_tcp * rk.gripT;
    c = T(1:2, 4)';
    yaw = atan2d(T(2, 1), T(1, 1));
    tilt = acosd(max(min(T(3, 3), 1), -1));

    names = {'tram nap', 'tram khay B', 'ngan keo May PT'};
    keys = {'fill', 'station', 'drawer'};
    xy = [g.fillXY; g.stationXY; g.drawerXY];
    zs = [g.stationZ, g.stationZ, g.drawerZ];
    other = app.S.racks(3 - ri).state;
    avail = [~strcmp(other, 'fill'), ~strcmp(other, 'station'), ...
        strcmp(app.S.an.state, 'open') && app.S.an.pos == 0 && ~any(strcmp(other, {'drawer', 'inside'}))];
    d = sqrt(sum((xy - c).^2, 2))';
    d(~avail) = inf;
    [err, k] = min(d);
    surf = g.tableZ;
    if isfinite(err) && all(abs(c - xy(k, :)) <= g.size(1:2) / 2)
        surf = zs(k);
    end
    drop = T(3, 4) - surf;

    if isfinite(err) && err <= 0.006 && abs(yaw) <= 5 && tilt <= 5 && drop <= 0.008
        app.S.racks(ri).state = keys{k};
        app.S.racks(ri).T = rackPoseAt(keys{k}, 0);
        showStatus(app, sprintf('[DAT KHAY %s] R%d -> %s | sai so %.1f mm | xoay %.1f deg | tha %.1f mm', ...
            rk.name, rIdx, names{k}, err * 1000, yaw, drop * 1000), 'ok');
        return;
    end

    app.S.racks(ri).state = 'free';
    app.S.racks(ri).T = trvec2tform_local([c, surf]) * rotz_tform(deg2rad(yaw));
    if drop > 0.030 && any(rk.slots)
        n = nnz(rk.slots);
        app.S.racks(ri).slots(:) = false;
        showStatus(app, sprintf('[KHAY ROI] R%d tha khay %s tu do cao %.0f mm - %d ong mau bi do! Bam XOA KHAY LAB (tab I/O).', ...
            rIdx, rk.name, drop * 1000, n), 'err');
    else
        tgt = 'tram khay';
        if isfinite(err), tgt = names{k}; end
        showStatus(app, sprintf(['[DAT KHAY %s - CHUA DAT] R%d: khay nam tu do, cach %s %.1f mm (<=6), ', ...
            'xoay %.1f deg (<=5), tha %.1f mm (<=8). Hut lai tay cam de chinh.'], ...
            rk.name, rIdx, tgt, err * 1000, yaw, drop * 1000), 'warn');
    end
end
