function applyProdParams(app)
% APPLYPRODPARAMS  Ghi so luong san xuat (S.prod) vao bien cua CA 2 tu de job doc (khong viet cung trong job):
%   I010 = so o moi khay (trayRows x trayCols), I011 = so cot,
%   R010 / R011 = buoc dich (mm, he WORLD) giua 2 cot / 2 hang cua khay tai tram xep cua tu
%   (khay tram xep 2 quay 180 deg -> buoc am).
%   Goi khi khoi dong, khi dat lai cell va truoc moi START.
    p = app.S.prod;
    st = rackGeom().st;
    for cab = 1:2
        if cab ~= app.S.viewCab && isempty(app.S.cabStore{cab}), continue; end
        s = st(rackStation('fill', cab));
        c = cosd(s.yaw);
        regI = cabGetField(app, cab, 'regI');
        regR = cabGetField(app, cab, 'regR');
        regI(11) = p.trayRows * p.trayCols;
        regI(12) = p.trayCols;
        regR(11) = c * p.pitchX;
        regR(12) = c * p.pitchY;
        cabSetField(app, cab, 'regI', regI);
        cabSetField(app, cab, 'regR', regR);
    end
end
