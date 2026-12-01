function [J, info] = jacobianR(app, rIdx, qDeg)
% JACOBIANR  Jacobi hinh hoc 6x6 tai TCP cua robot rIdx (he WORLD, van toc dai m/rad).
    [J, info] = jacobianMotoMINI(deg2rad(qDeg), getRobotBaseTform(app, rIdx), app.S.toolOffsetMM / 1000);
end
