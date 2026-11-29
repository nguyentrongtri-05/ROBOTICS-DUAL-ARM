function [rob, frame, shiftOn, shiftVec] = runContextBefore(app, idx)
    [rob, frame] = contextAt(app, idx - 1);
    shiftOn = false;
    shiftVec = [0; 0; 0];
    for k = 1:min(idx - 1, numel(app.S.prog.lines))
        uk = upper(app.S.prog.lines{k});
        if startsWith(uk, 'SFTOFF')
            shiftOn = false;
        elseif startsWith(uk, 'SFTON')
            [shiftVec, shiftOn] = getShiftVector(app, uk, app.S.prog);
        end
    end
end
