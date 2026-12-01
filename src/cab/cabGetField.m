function v = cabGetField(app, cab, name)
% CABGETFIELD  Doc truong rieng (cabFields) cua tu cab, du tu do dang hien hay khong.
    if cab == app.S.viewCab
        v = app.S.(name);
    else
        v = app.S.cabStore{cab}.(name);
    end
end
