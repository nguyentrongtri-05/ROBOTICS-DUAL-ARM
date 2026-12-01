function v = getOutput(app, n)
% GETOUTPUT  Trang thai OT#n nhin tu tu dang chay (S.curCab).
%   OT#1..8: bang S.out chung cua cell (OT#7 = den/coi rieng tung tu, S.lamp);
%   OT#9/10: tin hieu lien dong cua tu nay (S.xout), noi sang IN#10/11 cua tu kia.
    if n >= 9 && n <= 10
        v = app.S.xout(app.S.curCab, n - 8);
    elseif n == 7
        v = app.S.lamp(app.S.curCab);
    elseif n >= 1 && n <= 8
        v = app.S.out(n);
    else
        v = false;
    end
end
