function pv = currentPoseP(app, rIdx, frame)
    [~, T] = fkR(app, rIdx, app.S.qDeg(rIdx, :));
    if strcmp(frame, 'USER1')
        T = inv_tform(app.S.T_world_user1) * T;
    end
    pv = [T(1:3, 4)' * 1000, rad2deg(rotm2rpy_local(T(1:3, 1:3)))];
end
