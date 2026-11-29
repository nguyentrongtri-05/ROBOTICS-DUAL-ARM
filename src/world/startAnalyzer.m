function startAnalyzer(app)
    % Suon len OT#(6): co khay tren ngan keo -> dong ngan keo va phan tich.
    % Khong co khay: chi nhay man hinh may (kich may khong tai) nhu truoc.
    if ~strcmp(app.S.rack.state, 'drawer')
        return;
    end
    if ~app.S.analyzerReady
        showStatus(app, '[MAY PT] May phan tich dang BAN (IN#8 OFF) - khong nhan khay.', 'warn');
        return;
    end
    if ~strcmp(app.S.an.state, 'open')
        showStatus(app, '[MAY PT] May dang phan tich - bo qua lenh kich.', 'warn');
        return;
    end
    app.S.an.state = 'closing';
    app.S.an.t = 0;
    showStatus(app, sprintf('[MAY PT] Nhan khay %d mau - dong ngan keo, bat dau phan tich (IN#8 OFF).', ...
        nnz(app.S.rackSlots)), 'ok');
end
