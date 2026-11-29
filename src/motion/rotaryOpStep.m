function [op, st] = rotaryOpStep(app, op)
% ROTARYOPSTEP  Quay ban xoay them 1 buoc mo phong. st = 'run' | 'done'.
    op.k = op.k + 1;
    uu = 0.5 * (1 - cos(pi * op.k / op.nSteps));
    rotateTableTo(app, op.a0 + uu * (op.aGoal - op.a0));
    if op.k >= op.nSteps
        st = 'done';
    else
        st = 'run';
    end
end
