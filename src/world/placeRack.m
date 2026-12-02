function placeRack(app, rIdx, T_tcp)
    % Nha khay robot rIdx dang hut: dat dung 1 tram khay trong (tram xep F, cua ra M, ngan keo dau vao
    % May PT D) - lech XY <= 6 mm, xoay <= 5 deg so voi huong tram, tha <= 8 mm - thi khay khop vao tram;
    % neu khong, khay nam tu do tai cho tha.
    ri = rackHeldBy(app, rIdx);
    if ri == 0, return; end
    g = rackGeom();
    rk = app.S.racks(ri);
    T = T_tcp * rk.gripT;
    c = T(1:2, 4)';
    yaw = atan2d(T(2, 1), T(1, 1));
    tilt = acosd(max(min(T(3, 3), 1), -1));

    nS = numel(g.st);
    xy = reshape([g.st.xy], 2, nS)';
    avail = true(1, nS);
    for k = 1:nS
        avail(k) = rackAt(app, k) == 0;
        if strcmp(g.st(k).kind, 'drawer')
            i = g.st(k).side;
            avail(k) = avail(k) && strcmp(app.S.an(i).state, 'open') && app.S.an(i).pos == 0;
        end
    end
    d = sqrt(sum((xy - c).^2, 2))';
    d(~avail) = inf;
    [err, k] = min(d);
    surf = g.tableZ;
    if isfinite(err) && all(abs(c - xy(k, :)) <= g.size(1:2) / 2)
        surf = g.st(k).z;
    end
    drop = T(3, 4) - surf;
    dYaw = NaN;
    if isfinite(err)
        dYaw = abs(mod(yaw - g.st(k).yaw + 180, 360) - 180);
    end

    if isfinite(err) && err <= 0.006 && dYaw <= 5 && tilt <= 5 && drop <= 0.008
        app.S.racks(ri).state = g.st(k).kind;
        app.S.racks(ri).st = k;
        app.S.racks(ri).T = rackPoseAt(k, 0);
        showStatus(app, sprintf('[DAT KHAY %s] R%d -> %s | sai so %.1f mm | xoay %.1f deg | tha %.1f mm', ...
            rk.name, rIdx, g.st(k).name, err * 1000, dYaw, drop * 1000), 'ok');
        return;
    end

    app.S.racks(ri).state = 'free';
    app.S.racks(ri).st = 0;
    app.S.racks(ri).T = trvec2tform_local([c, surf]) * rotz_tform(deg2rad(yaw));
    if drop > 0.030 && any(rk.slots)
        n = nnz(rk.slots);
        app.S.racks(ri).slots(:) = false;
        showStatus(app, sprintf('[KHAY ROI] R%d tha khay %s tu do cao %.0f mm - %d ong mau bi do! Bam XOA KHAY LAB (tab I/O).', ...
            rIdx, rk.name, drop * 1000, n), 'err');
    else
        tgt = 'tram khay';
        if isfinite(err), tgt = g.st(k).name; end
        showStatus(app, sprintf(['[DAT KHAY %s - CHUA DAT] R%d: khay nam tu do, cach %s %.1f mm (<=6), ', ...
            'xoay %.1f deg (<=5), tha %.1f mm (<=8). Hut lai tay cam de chinh.'], ...
            rk.name, rIdx, tgt, err * 1000, dYaw, drop * 1000), 'warn');
    end
end
