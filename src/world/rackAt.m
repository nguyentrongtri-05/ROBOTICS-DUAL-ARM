function ri = rackAt(app, stIdx)
% RACKAT  Chi so khay dang nam tai tram stIdx (ke ca khay trong May PT cua dau vao do); 0 neu trong.
    ri = 0;
    for r = 1:numel(app.S.racks)
        rk = app.S.racks(r);
        if rk.st == stIdx && any(strcmp(rk.state, {'fill', 'out', 'drawer', 'inside'}))
            ri = r;
            return;
        end
    end
end
