function onCalcUserFrame(app, ~, ~)
    P = app.S.ufTeachPts;
    if any(isnan(P(:)))
        showStatus(app, '[USER FRAME] Can day du 3 diem ORG, XX, XY.', 'warn', false);
        return;
    end
    xv = P(2, :) - P(1, :);
    yv = P(3, :) - P(1, :);
    zv = cross(xv, yv);
    if norm(xv) < 5 || norm(zv) < 1e-3 * norm(xv) * max(norm(yv), 1)
        showStatus(app, '[USER FRAME] 3 diem trung nhau hoac thang hang - day lai!', 'warn');
        return;
    end
    xv = xv / norm(xv);
    zv = zv / norm(zv);
    yv = cross(zv, xv);
    T = eye(4);
    T(1:3, 1:3) = [xv', yv', zv'];
    T(1:3, 4) = P(1, :)' / 1000;
    yawDeg = atan2d(xv(2), xv(1));
    app.S.userFrameDef = [P(1, :), yawDeg];
    for m = 1:4
        app.UI.edtUF(m).String = sprintf('%.1f', app.S.userFrameDef(m));
    end
    applyUserFrameT(app, T);
    showStatus(app, sprintf('[USER#1] Da tinh tu 3 diem: goc (%.0f, %.0f, %.0f) mm, Rz ~ %.1f deg.', ...
        P(1, :), yawDeg), 'ok');
end
