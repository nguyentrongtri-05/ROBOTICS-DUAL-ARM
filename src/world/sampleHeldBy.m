function k = sampleHeldBy(app, rIdx)
% SAMPLEHELDBY  Chi so phoi mau (trong S.smp) dang duoc robot rIdx hut; 0 neu khong co.
    k = find(strcmp({app.S.smp.state}, sprintf('r%d_grip', rIdx)), 1);
    if isempty(k), k = 0; end
end
