function R = axang2rotm_local(w)
    theta = norm(w);
    if theta < 1e-9
        R = eye(3);
        return;
    end
    k = w(:) / theta;
    K = [0 -k(3) k(2); k(3) 0 -k(1); -k(2) k(1) 0];
    R = eye(3) + sin(theta) * K + (1 - cos(theta)) * (K * K);
end
