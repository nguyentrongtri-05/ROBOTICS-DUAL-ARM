function idx = cabTaskIdx(app, cab)
% CABTASKIDX  Vi tri task 'cab' cua tu dieu khien cab trong app.S.tasks (0 = khong co).
%   cab = 0: task 'cab' dau tien.
    idx = 0;
    for i = 1:numel(app.S.tasks)
        t = app.S.tasks{i};
        if strcmp(t.kind, 'cab') && (cab == 0 || t.cab == cab)
            idx = i;
            return;
        end
    end
end
