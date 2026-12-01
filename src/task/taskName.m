function s = taskName(id)
% TASKNAME  Ten task: 0 = job chinh cua tu dang hien (MAIN), 1/2 = SUB1/SUB2 (PSTART),
%   10 + k = job cua tu dieu khien k chay nen (cabTaskId).
    if id <= 0
        s = 'MAIN';
    elseif id > 10
        s = sprintf('TU %d', id - 10);
    else
        s = sprintf('SUB%d', id);
    end
end
