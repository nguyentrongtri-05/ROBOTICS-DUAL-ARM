function [T_tcp, A, thetaDeg] = fkDH(qDeg, T_world_base, toolMM)
% FKDH  Dong hoc thuan theo bang DH (dhParamsMotoMINI) - dung de doi chieu voi fkR.
%   [T_tcp, A, thetaDeg] = fkDH(qDeg, T_world_base, toolMM)
%   A{i}     : ma tran A_i (4x4, don vi m)
%   thetaDeg : theta_i (deg) = sgn_i * q_i + off_i
    P = dhParamsMotoMINI();
    thetaDeg = P.sgn .* qDeg(:)' + P.offDeg;
    A = cell(1, 6);
    T = T_world_base;
    for i = 1:6
        th = deg2rad(thetaDeg(i));
        al = deg2rad(P.alphaDeg(i));
        d = P.dMM(i) / 1000;
        a = P.aMM(i) / 1000;
        A{i} = [cos(th), -sin(th) * cos(al),  sin(th) * sin(al), a * cos(th)
                sin(th),  cos(th) * cos(al), -cos(th) * sin(al), a * sin(th)
                0,        sin(al),            cos(al),           d
                0,        0,                  0,                 1];
        T = T * A{i};
    end
    T_tcp = T * trvec2tform_local(toolMM(:)' / 1000);
end
