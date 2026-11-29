function s = taskName(id)
% TASKNAME  Ten task: 0 = job chinh (MAIN), n = SUBn (task con tao bang PSTART).
    if id <= 0
        s = 'MAIN';
    else
        s = sprintf('SUB%d', id);
    end
end
