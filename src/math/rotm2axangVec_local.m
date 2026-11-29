function w = rotm2axangVec_local(R)
    cosTheta = min(max((trace(R) - 1) / 2, -1), 1);
    theta = acos(cosTheta);
    if theta < 1e-6
        w = [0; 0; 0];
    elseif pi - theta < 1e-4
        % Gan 180 deg: lay truc tu cot lon nhat cua (R + I)/2
        M = (R + eye(3)) / 2;
        [~, k] = max(diag(M));
        axisV = M(:, k) / sqrt(max(M(k, k), 1e-12));
        w = theta * axisV / norm(axisV);
    else
        w = (theta / (2 * sin(theta))) * [R(3,2) - R(2,3); R(1,3) - R(3,1); R(2,1) - R(1,2)];
    end
end
