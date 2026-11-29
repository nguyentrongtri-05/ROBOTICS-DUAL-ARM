function exportCSVTo(app, p)
    cols = getRecColumns();
    fid = fopen(p, 'w', 'n', 'UTF-8');
    if fid == -1
        showStatus(app, ['[DATA] Khong ghi duoc file: ', p], 'err');
        return;
    end
    fprintf(fid, '%s\r\n', strjoin(cols, ','));
    fmt = [repmat('%.4f,', 1, numel(cols) - 1), '%.4f\r\n'];
    fprintf(fid, fmt, app.S.rec.data(1:app.S.rec.n, :)');
    fclose(fid);
    showStatus(app, sprintf('[DATA] Da xuat %d dong (%d cot) ra %s', app.S.rec.n, numel(cols), p), 'ok');
    logEvent(app, ['Xuat du lieu CSV: ', p]);
end
