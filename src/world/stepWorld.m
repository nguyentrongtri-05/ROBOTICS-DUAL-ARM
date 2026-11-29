function moved = stepWorld(app, dt)
    % Bang tai chay voi van toc S.convSpeed (m/s) trong khoang thoi gian dt (s).
    % Nhieu phoi tren cung bang tai xep hang, cach nhau toi thieu S.convGap.
    moved = false;
    if app.S.eStop, return; end
    moved = stepAnalyzer(app, dt);
    if isempty(app.S.smp), return; end
    st = {app.S.smp.state};
    if app.S.out(3)
        idx = find(strcmp(st, 'conv1'));
        if ~isempty(idx)
            ys = arrayfun(@(k) app.S.smp(k).pos(2), idx);
            [~, ord] = sort(ys, 'descend');     % phoi dau hang (gan cam bien) truoc
            lim = app.S.conv1StopY;
            for k = idx(ord)
                y0 = app.S.smp(k).pos(2);
                y1 = max(min(y0 + app.S.convSpeed * dt, lim), y0);
                if y1 > y0
                    app.S.smp(k).pos(2) = y1;
                    moved = true;
                end
                lim = y1 - app.S.convGap;
            end
        end
    end
    if app.S.out(4)
        idx = find(strcmp(st, 'conv2'));
        if ~isempty(idx)
            xs = arrayfun(@(k) app.S.smp(k).pos(1), idx);
            [~, ord] = sort(xs, 'descend');
            lim = app.S.conv2StopX;
            for k = idx(ord)
                x0 = app.S.smp(k).pos(1);
                x1 = max(min(x0 + app.S.convSpeed * dt, lim), x0);
                if x1 > x0
                    app.S.smp(k).pos(1) = x1;
                    moved = true;
                    if x0 < app.S.scanX && x1 >= app.S.scanX
                        scanSample(app, k);    % mau di qua cong quet ma vach
                    end
                end
                lim = x1 - app.S.convGap;
            end
        end
    end
end
