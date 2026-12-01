function cabSetField(app, cab, name, val)
% CABSETFIELD  Ghi truong rieng (cabFields) cua tu cab, du tu do dang hien hay khong.
    if cab == app.S.viewCab
        app.S.(name) = val;
    else
        app.S.cabStore{cab}.(name) = val;
    end
end
