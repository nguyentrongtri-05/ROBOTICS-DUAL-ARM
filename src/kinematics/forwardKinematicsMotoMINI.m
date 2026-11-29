function [T_links, T_tcp] = forwardKinematicsMotoMINI(qRad, T_world_base, toolM)
    if nargin < 3, toolM = [0 0 0.050]; end
    T0 = T_world_base;
    T1 = T0 * trvec2tform_local([0, 0, 0.103]) * rotz_tform(qRad(1));
    T2 = T1 * trvec2tform_local([0.020, 0, 0]) * roty_tform(qRad(2));
    T3 = T2 * trvec2tform_local([0, 0, 0.165]) * roty_tform(-qRad(3));
    T4 = T3 * trvec2tform_local([0.165, 0, 0]) * rotx_tform(-qRad(4));
    T5 = T4 * roty_tform(-qRad(5));
    T6 = T5 * rotz_tform(qRad(6));
    T_links = {T0, T1, T2, T3, T4, T5, T6};
    T_tool0 = T6 * trvec2tform_local([0, 0, -0.040]) * rotx_tform(pi);
    T_tcp   = T_tool0 * trvec2tform_local(toolM);
end
