function [rob, frame] = contextAt(app, idx)
    rob = app.S.viewCab;   % moi tu chi co 1 robot (R1 o TU 1, R2 o TU 2)
    frame = 'WORLD';
    for k = 1:min(idx, numel(app.S.prog.lines))
        u = upper(app.S.prog.lines{k});
        t = regexp(u, '^(?:SETROBOT|ROBOT)\s+([12])\s*$', 'tokens', 'once');
        if ~isempty(t)
            rob = str2double(t{1});
        elseif startsWith(u, 'UF#(1)') || startsWith(u, 'FRAME USER')
            frame = 'USER1';
        elseif startsWith(u, 'UF#(0)') || startsWith(u, 'FRAME WORLD') || startsWith(u, 'FRAME BASE')
            frame = 'WORLD';
        end
    end
end
