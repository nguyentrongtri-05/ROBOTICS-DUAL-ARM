function moved = stepAnalyzer(app, dt)
    % May trang thai May phan tich: open -> closing -> running -> opening -> open
    moved = false;
    g = rackGeom();
    switch app.S.an.state
        case 'closing'
            app.S.an.pos = min(app.S.an.pos + dt / g.tMove, 1);
            if app.S.an.pos >= 1
                app.S.an.state = 'running';
                app.S.an.t = 0;
            end
            moved = true;
        case 'running'
            app.S.an.t = app.S.an.t + dt;
            if app.S.an.t >= g.tRun
                n = 0;
                for r = find(ismember({app.S.racks.state}, {'drawer', 'inside'}))
                    n = n + nnz(app.S.racks(r).slots);
                    app.S.racks(r).slots(:) = false;
                end
                app.S.an.nDone = app.S.an.nDone + n;
                app.S.an.state = 'opening';
                showStatus(app, sprintf('[MAY PT] Phan tich xong %d mau (tong %d) - mo ngan keo tra khay rong.', ...
                    n, app.S.an.nDone), 'ok');
            end
            moved = true;
        case 'opening'
            app.S.an.pos = max(app.S.an.pos - dt / g.tMove, 0);
            if app.S.an.pos <= 0
                app.S.an.state = 'open';
                showStatus(app, '[MAY PT] Ngan keo da mo, khay rong san sang - IN#8 ON.', 'ok');
            end
            moved = true;
    end
    for r = find(ismember({app.S.racks.state}, {'drawer', 'inside'}))
        app.S.racks(r).T = rackPoseAt('drawer', app.S.an.pos);
        if app.S.an.pos > 0
            app.S.racks(r).state = 'inside';
        else
            app.S.racks(r).state = 'drawer';
        end
    end
end
