function [tf, idx] = cabRunning(app, cab)
% CABRUNNING  Tu dieu khien cab (2) co job dang chay nen (task 'cab', trang thai 'run')?
%   cab = 0: bat ky tu nao. idx = vi tri task trong app.S.tasks (0 neu khong co task cua tu).
    tf = false;
    idx = cabTaskIdx(app, cab);
    if idx > 0
        tf = strcmp(app.S.tasks{idx}.state, 'run');
    end
    if cab == 0 && ~tf
        for i = 1:numel(app.S.tasks)
            t = app.S.tasks{i};
            if strcmp(t.kind, 'cab') && strcmp(t.state, 'run')
                tf = true;
                idx = i;
                return;
            end
        end
    end
end
