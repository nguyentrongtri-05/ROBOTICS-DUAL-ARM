function placeSample(app, rIdx, T_tcp, k)
    c = heldCenter(app, T_tcp, k);
    no = app.S.smp(k).no;
    bottom = c(3) - 0.018;
    [surf, kind, tgt, slot, ri] = findSupport(app, c(1:2));
    drop = max(bottom - surf, 0);
    errXY = NaN;
    if ~isempty(tgt)
        errXY = norm(c(1:2) - tgt);
    end
    if strcmp(kind, 'bin')
        app.S.smp(k) = [];
        app.S.binCount = app.S.binCount + 1;
        b = 1 + (tgt(1) > 0.3);    % thung 1 canh R1, thung 2 canh R2
        app.S.binN(b) = app.S.binN(b) + 1;
        rec = struct('t', app.S.simTime, 'kind', kind, 'err', 0, 'drop', drop * 1000, ...
            'ok', true, 'robot', rIdx, 'slot', 0, 'rack', 0);
        app.S.places{end+1} = rec;
        if app.S.running && ~isempty(app.S.lastRun)
            app.S.lastRun.places{end+1} = rec;
        end
        showStatus(app, sprintf('[THUNG LOAI] R%d bo mau #%d vao thung loai %d (tong %d mau loai).', ...
            rIdx, no, b, app.S.binCount), 'ok');
        return;
    end
    fallen = drop > 0.030 || strcmp(kind, 'rackbusy');
    names = struct('rack', 'o khay', 'rackbusy', 'o khay DA CO MAU', 'racktop', 'mat khay (LECH O)', ...
        'conv1', 'Bang tai 1', 'conv2', 'Bang tai 2', 'free', 'mat ban');
    if fallen
        if strcmp(kind, 'rackbusy'), surf = -0.0245; end
        app.S.smp(k).state = 'fallen';
        app.S.smp(k).pos = [c(1:2), surf + 0.018];
    else
        switch kind
            case 'rack'
                app.S.racks(ri).slots(slot) = true;
                app.S.smp(k).state = 'none';     % mau nam trong khay (ve bang hRackSamples)
            case {'conv1', 'conv2'}
                app.S.smp(k).state = kind;
                app.S.smp(k).pos = [c(1:2), surf + 0.018];
            otherwise
                app.S.smp(k).state = 'free';
                app.S.smp(k).pos = [c(1:2), surf + 0.018];
        end
    end
    ok = ~fallen && ~any(strcmp(kind, {'free', 'racktop'})) && drop <= 0.005 && ...
        (isnan(errXY) || errXY <= 0.005);
    rec = struct('t', app.S.simTime, 'kind', kind, 'err', errXY * 1000, 'drop', drop * 1000, ...
        'ok', ok, 'robot', rIdx, 'slot', slot, 'rack', ri);
    app.S.places{end+1} = rec;
    if app.S.running && ~isempty(app.S.lastRun)
        app.S.lastRun.places{end+1} = rec;
    end
    if fallen
        showStatus(app, sprintf('[MAU ROI DO] R%d tha mau tai %s tu do cao %.0f mm!', rIdx, names.(kind), drop * 1000), 'warn');
    elseif ok
        if ri > 0, names.rack = sprintf('o %d khay %s', slot, app.S.racks(ri).name); end
        showStatus(app, sprintf('[DAT MAU] R%d -> %s | sai so %.1f mm | tha %.1f mm', rIdx, names.(kind), ...
            max(errXY, 0) * 1000, drop * 1000), 'ok');
    else
        showStatus(app, sprintf('[DAT MAU - CHUA DAT] R%d -> %s | sai so %.1f mm | tha %.1f mm', rIdx, names.(kind), ...
            errXY * 1000, drop * 1000), 'warn');
    end
    if strcmp(app.S.smp(k).state, 'none')
        app.S.smp(k) = [];
    end
end
