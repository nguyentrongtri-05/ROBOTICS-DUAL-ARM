function scanSample(app, k)
    % Tram quet ma vach tren Bang tai 2: doc nhan khi mau k di qua, chot ket qua vao IN#9
    % (giu nguyen toi khi mau tiep theo di qua cong quet).
    s = app.S.smp(k);
    app.S.scan.done = true;
    app.S.scan.ok = s.good;
    if s.good
        showStatus(app, sprintf('[QUET MA] Mau #%d: doc nhan OK -> IN#9 ON.', s.no), 'ok');
    else
        showStatus(app, sprintf('[QUET MA] Mau #%d: KHONG doc duoc nhan (NG) -> IN#9 OFF, can loai bo.', s.no), 'warn');
    end
end
