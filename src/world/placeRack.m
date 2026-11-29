function placeRack(app, rIdx, T_tcp)
    % Nha khay: dat dung tram / ngan keo (lech XY <= 6 mm, xoay <= 5 deg, tha <= 8 mm)
    % thi khay khop vao vi tri; neu khong, khay nam tu do tai cho tha.
    g = rackGeom();
    T = T_tcp * app.S.rack.gripT;
    c = T(1:2, 4)';
    yaw = atan2d(T(2, 1), T(1, 1));
    tilt = acosd(max(min(T(3, 3), 1), -1));

    names = {'tram khay', 'ngan keo May PT'};
    xy = [g.stationXY; g.drawerXY];
    zs = [g.stationZ, g.drawerZ];
    avail = [true, strcmp(app.S.an.state, 'open') && app.S.an.pos == 0];
    d = sqrt(sum((xy - c).^2, 2))';
    d(~avail) = inf;
    [err, k] = min(d);
    surf = g.tableZ;
    if isfinite(err) && all(abs(c - xy(k, :)) <= g.size(1:2) / 2)
        surf = zs(k);
    end
    drop = T(3, 4) - surf;

    if isfinite(err) && err <= 0.006 && abs(yaw) <= 5 && tilt <= 5 && drop <= 0.008
        if k == 1
            app.S.rack.state = 'station';
            app.S.rack.T = rackPoseAt('station', 0);
        else
            app.S.rack.state = 'drawer';
            app.S.rack.T = rackPoseAt('drawer', 0);
        end
        showStatus(app, sprintf('[DAT KHAY] R%d -> %s | sai so %.1f mm | xoay %.1f deg | tha %.1f mm', ...
            rIdx, names{k}, err * 1000, yaw, drop * 1000), 'ok');
        return;
    end

    app.S.rack.state = 'free';
    app.S.rack.T = trvec2tform_local([c, surf]) * rotz_tform(deg2rad(yaw));
    if drop > 0.030 && any(app.S.rackSlots)
        n = nnz(app.S.rackSlots);
        app.S.rackSlots(:) = false;
        showStatus(app, sprintf('[KHAY ROI] R%d tha khay tu do cao %.0f mm - %d ong mau bi do! Bam XOA KHAY LAB (tab I/O).', ...
            rIdx, drop * 1000, n), 'err');
    else
        tgt = 'tram khay';
        if isfinite(err), tgt = names{k}; end
        showStatus(app, sprintf(['[DAT KHAY - CHUA DAT] R%d: khay nam tu do, cach %s %.1f mm (<=6), ', ...
            'xoay %.1f deg (<=5), tha %.1f mm (<=8). Hut lai tay cam de chinh.'], ...
            rIdx, tgt, err * 1000, yaw, drop * 1000), 'warn');
    end
end
