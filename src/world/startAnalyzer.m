function startAnalyzer(app, i)
    % Suon len OT#6 (dau vao 1, TU 1) / OT#8 (dau vao 2, TU 2): co khay tren ngan keo dau vao i
    % -> dong ngan keo va phan tich. Hai dau vao chay doc lap.
    if nargin < 2, i = 1; end
    ri = rackAt(app, rackStation('drawer', i));
    if ri == 0 || ~strcmp(app.S.racks(ri).state, 'drawer')
        return;
    end
    if ~app.S.analyzerReady
        showStatus(app, sprintf('[MAY PT] May phan tich dang BAN - dau vao %d khong nhan khay.', i), 'warn');
        return;
    end
    if ~strcmp(app.S.an(i).state, 'open')
        showStatus(app, sprintf('[MAY PT] Dau vao %d dang phan tich - bo qua lenh kich.', i), 'warn');
        return;
    end
    app.S.an(i).state = 'closing';
    app.S.an(i).t = 0;
    showStatus(app, sprintf('[MAY PT] Dau vao %d nhan khay %s (%d mau) - dong ngan keo, bat dau phan tich.', ...
        i, app.S.racks(ri).name, nnz(app.S.racks(ri).slots)), 'ok');
end
