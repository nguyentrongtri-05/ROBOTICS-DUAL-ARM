function scanSample(app, k)
    % Cong quet ma vach tren bang tai (truoc tram 1): doc nhan khi mau k di qua. Ket qua luu theo
    % tung mau (IN#9 bao ket qua cua mau dang nam o tram gap cua tu) va chot vao S.scan
    % (IN#9 khi tram gap trong, va den bao tren cong quet).
    s = app.S.smp(k);
    app.S.smp(k).scanned = true;
    app.S.scan.done = true;
    app.S.scan.ok = s.good;
    if s.good
        showStatus(app, sprintf('[QUET MA] Mau #%d: doc nhan OK.', s.no), 'ok');
    else
        showStatus(app, sprintf('[QUET MA] Mau #%d: KHONG doc duoc nhan (NG) -> IN#9 OFF, can loai bo.', s.no), 'warn');
    end
end
