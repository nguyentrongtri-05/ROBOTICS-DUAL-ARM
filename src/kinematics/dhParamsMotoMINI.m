function P = dhParamsMotoMINI()
% DHPARAMSMOTOMINI  Bang Denavit-Hartenberg (chuan) cua MotoMINI, khop voi forwardKinematicsMotoMINI.
%   A_i = Rz(theta_i) * Tz(d_i) * Tx(a_i) * Rx(alpha_i),   theta_i = sgn_i * q_i + off_i
%   T_base_flange = A1*A2*...*A6 ;  T_TCP = T_world_base * T_base_flange * Tool
%   Dau / offset cua theta: goc 0 cua Yaskawa (URDF) khac goc 0 theo quy uoc DH,
%   va mot so khop quay nguoc chieu truc z_(i-1) cua DH.
%   P.sgn, P.offDeg, P.dMM, P.aMM, P.alphaDeg : 1x6
    P.sgn      = [ 1,   1,   -1,   -1,  -1,  -1];
    P.offDeg   = [ 0, -90,  180,  180,  90,   0];
    P.dMM      = [103,  0,    0,  165,   0,  40];
    P.aMM      = [ 20, 165,   0,    0,   0,   0];
    P.alphaDeg = [-90,   0,  90,   90, -90,   0];
end
