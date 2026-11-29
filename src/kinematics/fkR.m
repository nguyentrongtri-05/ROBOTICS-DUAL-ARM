function [T_links, T_tcp] = fkR(app, rIdx, qDeg)
    [T_links, T_tcp] = forwardKinematicsMotoMINI(deg2rad(qDeg), getRobotBaseTform(app, rIdx), app.S.toolOffsetMM / 1000);
end
