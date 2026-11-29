function [qDeg, ok] = ikR(app, rIdx, T_goal, qSeedDeg)
    [qRad, ok] = solveIKMotoMINI(T_goal, deg2rad(qSeedDeg), getRobotBaseTform(app, rIdx), ...
        app.S.jointLimitsDeg, app.S.toolOffsetMM / 1000);
    qDeg = rad2deg(qRad);
end
