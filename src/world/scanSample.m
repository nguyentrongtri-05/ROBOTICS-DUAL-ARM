function scanSample(app, k)
    % Tram quet ma vach tren Bang tai 2: doc nhan khi mau k di qua. Ket qua luu theo tung mau
    % (IN#9 bao ket qua cua mau dang nam o cuoi BT2) va chot vao S.scan (IN#9 khi cuoi BT2 trong).
    s = app.S.smp(k);
    app.S.smp(k).scanned = true;
    app.S.scan.done = true;
    app.S.scan.ok = s.good;
    if s.good
        showStatus(app, sprintf('[QUET MA] Mau #%d: doc nhan OK -> IN#9 ON.', s.no), 'ok');
    else
        showStatus(app, sprintf('[QUET MA] Mau #%d: KHONG doc duoc nhan (NG) -> IN#9 OFF, can loai bo.', s.no), 'warn');
    end
end
