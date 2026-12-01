function id = cabTaskId(cab)
% CABTASKID  Ma task (S.curTask, S.axisOwner) cua job dang chay tren tu dieu khien cab.
%   0 = job chinh cua tu dang hien, 1/2 = SUB1/SUB2 (PSTART), 10 + cab = tu dieu khien khac.
    id = 10 + cab;
end
