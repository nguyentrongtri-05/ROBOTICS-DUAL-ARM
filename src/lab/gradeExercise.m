function rows = gradeExercise(app, id)
    rows = cell(0, 3);
    lr = app.S.lastRun;
    ran = ~isempty(lr) && lr.startSim >= app.S.lab.startSim;
    ex = getLabExercises(app.S.lab3Target, app.S.lab3Baseline, app.S.lab3Lot);
    key = ex(id).key;
    if ~any(strcmp(key, {'intro', 'jog'})) && ~ran
        rows(end+1, :) = {'Da chay job trong bai', 'chua chay (PLAY > START)', 0};
        return;
    end
    switch key
        case 'intro'
            L = app.S.prog.lines;
            nMov = sum(~cellfun(@isempty, regexp(upper(L), '^(MOVJ|MOVL|MOVC)\s+[CP]\d+', 'once')));
            rows(end+1, :) = {'Day it nhat 2 diem (+ MOVJ / + MOVL)', sprintf('%d lenh di chuyen', nMov), nMov >= 2};
            span = taughtSpanMM(app);
            rows(end+1, :) = {'Cac diem day cach nhau >= 20 mm', sprintf('%.1f mm', span), span >= 20};
            errs = collectJobIssues(app);
            if nMov == 0
                rows(end+1, :) = {'Job CHECK khong loi', 'job chua co lenh di chuyen', 0};
            else
                rows(end+1, :) = {'Job CHECK khong loi', sprintf('%d loi', numel(errs)), isempty(errs)};
            end
            nF = app.S.lab.fwdSteps;
            rows(end+1, :) = {'Chay thu bang FWD trong TEACH', sprintf('%d lan FWD (>= 2)', nF), nF >= 2};
            if ran
                rows(end+1, :) = {'Chay PLAY toi END', sprintf('%s / %s', lr.mode, lr.stopReason), ...
                    strcmp(lr.mode, 'PLAY') && strcmp(lr.stopReason, 'end')};
                rows(end+1, :) = {'Khong alarm khi chay', sprintf('%d alarm', lr.alarms), lr.alarms == 0};
            else
                rows(end+1, :) = {'Chay PLAY toi END', 'chua chay (PLAY > START)', 0};
                rows(end+1, :) = {'Khong alarm khi chay', '-', 0};
            end
        case 'jog'
            [~, T] = fkR(app, 1, app.S.qDeg(1, :));
            ep = norm(T(1:3, 4) - app.S.lab.targetT(1:3, 4)) * 1000;
            ea = rad2deg(norm(rotm2axangVec_local(app.S.lab.targetT(1:3, 1:3)' * T(1:3, 1:3))));
            rows(end+1, :) = {'Sai so vi tri TCP R1', sprintf('%.2f mm (<= 2.0)', ep), ep <= 2.0};
            rows(end+1, :) = {'Sai so huong dau hut', sprintf('%.2f deg (<= 2.0)', ea), ea <= 2.0};
            rows(end+1, :) = {'Khong phat sinh alarm', sprintf('%d alarm', app.S.lab.alarms), app.S.lab.alarms == 0};
            rows(end+1, :) = {'Lan jog bi chan do va cham', sprintf('%d lan', app.S.lab.blocked), NaN};
        case 'pick'
            rows(end+1, :) = {'Chay PLAY toi END', sprintf('%s / %s', lr.mode, lr.stopReason), ...
                strcmp(lr.mode, 'PLAY') && strcmp(lr.stopReason, 'end')};
            rows(end+1, :) = {'Khong alarm khi chay', sprintf('%d alarm', lr.alarms), lr.alarms == 0};
            pl = lastPlaceOfKind(lr.places, 'rack');
            inA = ~isempty(pl) && isfield(pl, 'rack') && pl.rack == 1;
            if inA, s0 = sprintf('o %d khay A1', pl.slot); else, s0 = 'khong'; end
            rows(end+1, :) = {'Mau nam trong o khay A1 (tram xep 1)', s0, inA};
            if isempty(pl)
                rows(end+1, :) = {'Sai so dat so voi tam o khay', 'khong co lan dat vao o khay', 0};
                rows(end+1, :) = {'Do cao tha mau', '-', 0};
            else
                rows(end+1, :) = {'Sai so dat so voi tam o khay', sprintf('%.2f mm (<= 5.0)', pl.err), pl.err <= 5};
                rows(end+1, :) = {'Do cao tha mau', sprintf('%.2f mm (<= 5.0)', pl.drop), pl.drop <= 5};
            end
            hasWait = any(contains(upper(lr.jobLines), 'WAIT IN#(1)'));
            rows(end+1, :) = {'Job co cho cam bien WAIT IN#(1)', onOff(hasWait, 'co', 'khong'), hasWait};
        case 'cycle'
            rows(end+1, :) = {'Chay PLAY voi OVR = 100%', sprintf('%s, OVR min %d%%', lr.mode, lr.minOvr), ...
                strcmp(lr.mode, 'PLAY') && lr.minOvr == 100};
            rows(end+1, :) = {'Ket thuc END, khong alarm', sprintf('%s, %d alarm', lr.stopReason, lr.alarms), ...
                strcmp(lr.stopReason, 'end') && lr.alarms == 0};
            nOk = 0;
            worst = 0;
            for k = 1:numel(lr.places)
                p = lr.places{k};
                if strcmp(p.kind, 'rack')
                    worst = max([worst, p.err, p.drop]);
                    if p.ok, nOk = nOk + 1; end
                end
            end
            rows(end+1, :) = {'>= 6 mau vao dung o khay (<= 5 mm)', sprintf('%d mau dat, xau nhat %.2f mm', nOk, worst), nOk >= 6};
            if isempty(lr.cycleTimes)
                rows(end+1, :) = {'Thoi gian chu ky (mo phong)', 'khong co chu ky hoan chinh', 0};
            else
                ct = lr.cycleTimes(end);
                rows(end+1, :) = {'Thoi gian chu ky (mo phong)', ...
                    sprintf('%.2f s (<= %.1f s, mau %.1f s)', ct, app.S.lab3Target, app.S.lab3Baseline), ct <= app.S.lab3Target};
            end
        case 'fault'
            dur = lr.endSim - lr.startSim;
            rows(end+1, :) = {'Loi cam bien IN#1 duoc gia lap', onOff(app.S.fault.in1Stuck, 'co', 'khong'), NaN};
            rows(end+1, :) = {'Khong treo: dung bang END/PAUSE <= 20 s', sprintf('%s sau %.1f s', lr.stopReason, dur), ...
                any(strcmp(lr.stopReason, {'end', 'pause'})) && dur <= 20};
            rows(end+1, :) = {'Robot khong bat hut OT#(1)', onOff(lr.outEverOn(1), 'da bat', 'khong bat'), ~lr.outEverOn(1)};
            rows(end+1, :) = {'Bat den canh bao OT#(7)', onOff(lr.outEverOn(7), 'da bat', 'khong bat'), lr.outEverOn(7)};
            rows(end+1, :) = {'Bang tai (OT#3) da tat', onOff(app.S.out(3), 'van chay', 'da tat'), ~app.S.out(3)};
            rows(end+1, :) = {'Khong alarm khi chay', sprintf('%d alarm', lr.alarms), lr.alarms == 0};
    end
    for k = 1:size(rows, 1)
        if islogical(rows{k, 3}), rows{k, 3} = double(rows{k, 3}); end
    end
end

function pl = lastPlaceOfKind(places, kind)
    pl = [];
    for k = numel(places):-1:1
        if strcmp(places{k}.kind, kind)
            pl = places{k};
            return;
        end
    end
end

function span = taughtSpanMM(app)
% Khoang cach lon nhat (mm) giua cac diem TCP da day trong job (bien C tinh FK theo R1,
% bien P lay X Y Z). Neu job dung USER#1 thi chi so sanh cac diem cung loai.
    ptsC = zeros(0, 3);
    kC = keys(app.S.prog.posC);
    for i = 1:numel(kC)
        [~, T] = fkR(app, 1, app.S.prog.posC(kC{i}));
        ptsC(end+1, :) = T(1:3, 4)' * 1000; %#ok<AGROW>
    end
    ptsP = zeros(0, 3);
    kP = keys(app.S.prog.posP);
    for i = 1:numel(kP)
        v = app.S.prog.posP(kP{i});
        ptsP(end+1, :) = v(1:3); %#ok<AGROW>
    end
    usesUser = any(~cellfun(@isempty, regexp(upper(app.S.prog.lines), '^(UF#\(1\)|FRAME USER)', 'once')));
    if usesUser
        span = max(maxPairDist(ptsC), maxPairDist(ptsP));
    else
        span = maxPairDist([ptsC; ptsP]);
    end
end

function d = maxPairDist(P)
    d = 0;
    if size(P, 1) < 2, return; end
    D = sqrt(sum((permute(P, [1 3 2]) - permute(P, [3 1 2])).^2, 3));
    d = max(D(:));
end
