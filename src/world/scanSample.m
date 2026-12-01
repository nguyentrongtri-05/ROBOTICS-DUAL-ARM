function scanSample(app, k, lane)
    % Cong quet ma vach tren Bang tai <lane> (1 = BT1 truoc R1, 2 = BT2 truoc R2): doc nhan khi mau k
    % di qua. Ket qua luu theo tung mau (IN#9 bao ket qua cua mau dang nam o chan cuoi bang tai cua tu)
    % va chot vao S.scan(lane) (IN#9 khi chan cuoi trong).
    s = app.S.smp(k);
    app.S.smp(k).scanned = true;
    app.S.scan(lane).done = true;
    app.S.scan(lane).ok = s.good;
    if s.good
        showStatus(app, sprintf('[QUET MA BT%d] Mau #%d: doc nhan OK -> IN#9 ON.', lane, s.no), 'ok');
    else
        showStatus(app, sprintf('[QUET MA BT%d] Mau #%d: KHONG doc duoc nhan (NG) -> IN#9 OFF, can loai bo.', lane, s.no), 'warn');
    end
end
