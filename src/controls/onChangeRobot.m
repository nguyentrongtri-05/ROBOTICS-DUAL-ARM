function onChangeRobot(app, src, ~)
% ONCHANGEROBOT  Bo chon tren thanh he thong: cam Teach Pendant cua TU 1 (R1 + Truc A) hay TU 2 (R2).
    switchPendant(app, src.Value);
end
