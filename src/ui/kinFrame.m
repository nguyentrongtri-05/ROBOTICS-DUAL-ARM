function [T_ref, tag, useUser] = kinFrame(app)
% KINFRAME  He toa do hien thi cua bang DONG HOC: USER#1 neu COORD = USER#1, con lai WORLD.
    useUser = strcmp(app.S.coordMode, 'USER1');
    if useUser
        T_ref = app.S.T_world_user1;
        tag = 'USER#1';
    else
        T_ref = eye(4);
        tag = 'WORLD';
    end
end
