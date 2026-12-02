function moved = stepAnalyzer(app, dt)
    % May trang thai tung dau vao May phan tich: open -> closing -> running -> opening -> open.
    % Phan tich xong: mau trong khay duoc tieu thu, ngan keo mo ra va khay rong duoc day sang
    % cua ra cung phia (tram M) neu cua ra dang trong (neu khong, khay rong nam lai tren ngan keo).
    moved = false;
    g = rackGeom();
    for i = 1:numel(app.S.an)
        dIdx = rackStation('drawer', i);
        switch app.S.an(i).state
            case 'closing'
                app.S.an(i).pos = min(app.S.an(i).pos + dt / g.tMove, 1);
                if app.S.an(i).pos >= 1
                    app.S.an(i).state = 'running';
                    app.S.an(i).t = 0;
                end
                moved = true;
            case 'running'
                app.S.an(i).t = app.S.an(i).t + dt;
                if app.S.an(i).t >= g.tRun
                    ri = rackAt(app, dIdx);
                    n = 0;
                    if ri > 0
                        n = nnz(app.S.racks(ri).slots);
                        app.S.racks(ri).slots(:) = false;
                    end
                    app.S.an(i).nDone = app.S.an(i).nDone + n;
                    app.S.an(i).state = 'opening';
                    showStatus(app, sprintf('[MAY PT] Dau vao %d: phan tich xong %d mau (tong %d) - tra khay rong.', ...
                        i, n, sum([app.S.an.nDone])), 'ok');
                end
                moved = true;
            case 'opening'
                app.S.an(i).pos = max(app.S.an(i).pos - dt / g.tMove, 0);
                if app.S.an(i).pos <= 0
                    app.S.an(i).state = 'open';
                    ejectToOut(app, i, dIdx);
                end
                moved = true;
        end
        ri = rackAt(app, dIdx);
        if ri > 0
            app.S.racks(ri).T = rackPoseAt(dIdx, app.S.an(i).pos);
            if app.S.an(i).pos > 0
                app.S.racks(ri).state = 'inside';
            else
                app.S.racks(ri).state = 'drawer';
            end
        end
    end
end

function ejectToOut(app, i, dIdx)
    % Day khay rong vua phan tich tu ngan keo sang cua ra (tram M) cung phia
    ri = rackAt(app, dIdx);
    if ri == 0, return; end
    mIdx = rackStation('out', i);
    if rackAt(app, mIdx) > 0
        showStatus(app, sprintf('[MAY PT] Cua ra %d dang co khay - khay %s rong nam lai tren ngan keo.', ...
            i, app.S.racks(ri).name), 'warn');
        return;
    end
    app.S.racks(ri).state = 'out';
    app.S.racks(ri).st = mIdx;
    app.S.racks(ri).T = rackPoseAt(mIdx, 0);
    showStatus(app, sprintf('[MAY PT] Khay %s rong da ra cua ra %d - dau vao %d san sang.', ...
        app.S.racks(ri).name, i, i), 'ok');
end
