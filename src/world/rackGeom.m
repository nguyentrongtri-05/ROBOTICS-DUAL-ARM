function g = rackGeom()
    % Kich thuoc khay mau 6 o, tay cam, ngan keo May phan tich va bang cac tram dat khay (m, s, deg).
    % He toa do khay: goc = tam mat day khay, X / Y song song canh khay, tay cam o phia +Y cua khay.
    % v9: moi robot co 3 tram khay o phia cua minh (khong robot nao voi sang phia ben kia):
    %   F = tram xep (robot xep mau vao khay), D = dau vao May PT (ngan keo keo vao +Y),
    %   M = cua ra (May PT tra khay rong da phan tich). Moi phia 2 khay: 1 khay dang xep, 1 khay du phong.
    g.size = [0.16, 0.12, 0.035];
    g.stationZ = -0.0595;                 % mat day khay khi dat tren ban (tram F / M)
    g.handleMin = [-0.050, 0.045, 0.035]; % hop tay cam (he khay)
    g.handleMax = [ 0.050, 0.060, 0.110];
    g.gripLocal = [0, 0.0525, 0.110];     % diem hut: giua mat tren tay cam
    g.gripHalfLen = 0.040;                % hut duoc trong +-40 mm doc tay cam
    g.slotZ = 0.0645;                     % tam ong mau trong o (he khay)
    g.drawerZ = -0.047;                   % mat ngan keo
    g.drawerTravel = 0.19;                % hanh trinh ngan keo vao trong may (+Y)
    g.tMove = 1.5;                        % thoi gian dong / mo ngan keo (s)
    g.tRun = 4.0;                         % thoi gian phan tich (s)
    g.tableZ = -0.0595;                   % mat day khay khi dat tu do tren ban
    sZ = g.stationZ; dZ = g.drawerZ;
    g.st = struct( ...
        'key',  {'F1', 'M1', 'D1', 'F2', 'M2', 'D2'}, ...
        'kind', {'fill', 'out', 'drawer', 'fill', 'out', 'drawer'}, ...
        'side', {1, 1, 1, 2, 2, 2}, ...
        'xy',   {[-0.02 -0.24], [-0.17 0.10], [-0.02 0.24], [0.38 0.24], [0.66 0.06], [0.58 0.24]}, ...
        'z',    {sZ, sZ, dZ, sZ, sZ, dZ}, ...
        'yaw',  {0, 180, 180, 180, 90, 180}, ...
        'name', {'tram xep 1', 'cua ra 1', 'dau vao 1 May PT', 'tram xep 2', 'cua ra 2', 'dau vao 2 May PT'});
end
