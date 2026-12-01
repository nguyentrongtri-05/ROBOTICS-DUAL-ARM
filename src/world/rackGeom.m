function g = rackGeom()
    % Kich thuoc khay mau 6 o, tay cam va ngan keo May phan tich (m, s).
    % He toa do khay: goc = tam mat day khay, X / Y song song canh khay.
    % Co 2 khay: khay A o TRAM NAP (giua 2 robot, R1 xep mau), khay B o TRAM KHAY B (canh R2).
    g.size = [0.16, 0.12, 0.035];
    g.fillXY = [0.27, 0.03];              % tram nap khay A: R1 xep mau, R2 hut tay cam dua di
    g.stationXY = [0.78, -0.02];          % tram khay B tren ban (R2 xep mau)
    g.stationZ = -0.0595;                 % mat day khay tai tram (ca 2 tram)
    g.handleMin = [-0.050, 0.045, 0.035]; % hop tay cam (he khay)
    g.handleMax = [ 0.050, 0.060, 0.110];
    g.gripLocal = [0, 0.0525, 0.110];     % diem hut: giua mat tren tay cam
    g.gripHalfLen = 0.040;                % hut duoc trong +-40 mm doc tay cam
    g.slotZ = 0.0645;                     % tam ong mau trong o (he khay)
    g.drawerXY = [0.793, 0.115];          % tam khay khi nam tren ngan keo da keo ra
    g.drawerZ = -0.047;                   % mat ngan keo
    g.drawerTravel = 0.19;                % hanh trinh ngan keo vao trong may (+X)
    g.tMove = 1.5;                        % thoi gian dong / mo ngan keo (s)
    g.tRun = 4.0;                         % thoi gian phan tich (s)
    g.tableZ = -0.0595;                   % mat day khay khi dat tu do tren ban
end
