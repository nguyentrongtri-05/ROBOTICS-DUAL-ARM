function T_base = getRobotBaseTform(app, rIdx)
    if rIdx == 1
        T_base = app.S.T_world_r1;
    else
        T_base = app.S.T_world_r2;
    end
end
