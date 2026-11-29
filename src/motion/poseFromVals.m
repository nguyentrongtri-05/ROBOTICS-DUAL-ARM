function T = poseFromVals(app, vals, useUser)
    T = eye(4);
    T(1:3, 1:3) = rpy2rotm_local(deg2rad(vals(4)), deg2rad(vals(5)), deg2rad(vals(6)));
    T(1:3, 4) = vals(1:3)' / 1000;
    if useUser
        T = app.S.T_world_user1 * T;
    end
end
