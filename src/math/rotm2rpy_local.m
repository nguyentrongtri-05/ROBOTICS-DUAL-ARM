function rpy = rotm2rpy_local(R)
    sy = sqrt(R(1,1)^2 + R(2,1)^2);
    if sy > 1e-6
        r = atan2(R(3,2), R(3,3));
        p = atan2(-R(3,1), sy);
        y = atan2(R(2,1), R(1,1));
    else
        r = atan2(-R(2,3), R(2,2));
        p = atan2(-R(3,1), sy);
        y = 0;
    end
    rpy = [r, p, y];
end
