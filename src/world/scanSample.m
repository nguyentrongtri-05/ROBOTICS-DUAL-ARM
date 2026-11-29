function scanSample(app)
    % Tram quet ma vach tren Bang tai 2: doc nhan khi mau di qua, chot ket qua vao IN#9
    app.S.scan.done = true;
    app.S.scan.ok = app.S.sampleGood;
    if app.S.scan.ok
        showStatus(app, sprintf('[QUET MA] Mau #%d: doc nhan OK -> IN#9 ON.', app.S.sampleNo), 'ok');
    else
        showStatus(app, sprintf('[QUET MA] Mau #%d: KHONG doc duoc nhan (NG) -> IN#9 OFF, can loai bo.', app.S.sampleNo), 'warn');
    end
end
