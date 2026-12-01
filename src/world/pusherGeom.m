function g = pusherGeom()
% PUSHERGEOM  Kich thuoc xi lanh day mau (OT#8) tu Truc A sang dau Bang tai 2 (don vi m, s).
%   Truc A quay 90 deg dua vong mau toi (0.29, 0.26) - thang hang voi Bang tai 2.
%   Xi lanh dat phia sau Truc A, day mau theo +X qua tam chuyen tiep len dau BT2.
    g.y = 0.26;                    % duong tam day (trung truc Bang tai 2)
    g.z = 0.021;                   % cao do tam phoi = truc xi lanh
    g.r = 0.018;                   % ban kinh phoi mau
    g.tip0 = 0.265;                % mat dau day khi thu ve (ngoai duong quay cua mau tren Truc A)
    g.xOut = 0.375;                % tam phoi sau khi day het hanh trinh (nam tron tren BT2)
    g.stroke = g.xOut - g.r - g.tip0;   % hanh trinh 0.092 m
    g.tStroke = 0.25;              % thoi gian day / thu het hanh trinh
    g.xBelt = 0.35;                % mep dau mat bang tai 2
    g.bodyX = [0.105 0.215];       % than xi lanh (doc truc X)
end
