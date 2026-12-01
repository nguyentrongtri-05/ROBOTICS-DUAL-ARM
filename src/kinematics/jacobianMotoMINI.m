function [J, info] = jacobianMotoMINI(qRad, T_world_base, toolM)
% JACOBIANMOTOMINI  Ma tran Jacobi hinh hoc 6x6 cua MotoMINI tai TCP (he WORLD).
%   [J, info] = jacobianMotoMINI(qRad, T_world_base, toolM)
%   J(1:3, i) = z_i x (p_tcp - p_i)   (van toc dai TCP, m/rad)
%   J(4:6, i) = z_i                    (van toc goc, rad/rad)
%   voi z_i la truc quay cua khop i (da tinh chieu quay) va p_i la goc khung khop i.
%   info.axes (3x6), info.origins (3x6), info.pTcp, info.pWrist: phuc vu ve / phan tich ky di.
    if nargin < 3, toolM = [0 0 0.050]; end
    [T_links, T_tcp] = forwardKinematicsMotoMINI(qRad, T_world_base, toolM);
    % Truc quay tung khop theo khung cuc bo (xem forwardKinematicsMotoMINI):
    % S: +z, L: +y, U: -y, R: -x, B: -y, T: +z
    axLocal = [0 0 1; 0 1 0; 0 -1 0; -1 0 0; 0 -1 0; 0 0 1]';
    pTcp = T_tcp(1:3, 4);
    J = zeros(6, 6);
    zAx = zeros(3, 6);
    org = zeros(3, 6);
    for i = 1:6
        Ti = T_links{i + 1};
        z = Ti(1:3, 1:3) * axLocal(:, i);
        p = Ti(1:3, 4);
        J(1:3, i) = cross(z, pTcp - p);
        J(4:6, i) = z;
        zAx(:, i) = z;
        org(:, i) = p;
    end
    info.axes = zAx;
    info.origins = org;
    info.pTcp = pTcp;
    info.pWrist = T_links{6}(1:3, 4);   % tam co tay (giao diem truc R, B, T)
end
