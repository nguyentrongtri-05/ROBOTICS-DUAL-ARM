function jogHoldTick(app)
% JOGHOLDTICK  Goi tu onWorldTick khi dang giu nut jog: sau S.jogHoldDelay thi moi nhip jog them
%   (buoc getJogSteps) x (thoi gian tu nhip truoc / 0.05 s) -> toc do = buoc / 0.05 s, khong phu thuoc
%   nhip timer (moi lan ve lai ton hang chuc ms). Robot khong nhuc nhich (gioi han khop, IK, va cham,
%   khong duoc jog) -> tu dung giu.
    h = app.S.jogHold;
    if toc(h.t0) < app.S.jogHoldDelay
        h.tLast = tic;
        app.S.jogHold = h;
        return;
    end
    scale = min(toc(h.tLast) / 0.05, 4);
    h.tLast = tic;
    app.S.jogHold = h;
    q0 = app.S.qDeg;
    h.fn(scale);
    if isequal(q0, app.S.qDeg)
        stopJogHold(app);
    end
end
