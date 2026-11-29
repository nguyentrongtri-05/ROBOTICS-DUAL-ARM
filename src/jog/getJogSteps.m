function [dJ, dL, dR] = getJogSteps(app)
    jS = [0.2 1.0 3.0 6.0];        % deg moi lan nhan
    lS = [0.5 2.0 6.0 12.0];       % mm moi lan nhan
    rS = [0.2 1.0 3.0 6.0];        % deg moi lan nhan (xoay TCP)
    k = app.S.spdLevel;
    dJ = jS(k);
    dL = lS(k) / 1000;
    dR = deg2rad(rS(k));
end
