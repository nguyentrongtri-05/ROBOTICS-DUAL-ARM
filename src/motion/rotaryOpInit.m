function op = rotaryOpInit(app, angGoal, vj)
% ROTARYOPINIT  Chuan bi chuyen dong ban xoay Truc A de chay tung buoc.
    angGoal = min(max(angGoal, -180), 180);
    a0 = app.S.rotaryAngleDeg;
    vj = min(max(vj, 1), 100);
    T = max(abs(angGoal - a0) / (360 * vj / 100) / speedFactor(app), 0.15);
    op.type = 'rotary';
    op.rIdx = 3;            % truc 3 = EXTA (dung cho kiem tra tranh chap dieu khien)
    op.a0 = a0;
    op.aGoal = angGoal;
    op.nSteps = max(1, ceil(T / app.S.simDt - 1e-9));
    op.k = 0;
end
