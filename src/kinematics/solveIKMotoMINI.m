function [qSolRad, isSuccess] = solveIKMotoMINI(T_target_world, qSeedRad, T_world_base, jointLimitsDeg, toolM)
    if nargin < 5, toolM = [0 0 0.050]; end
    limRad = deg2rad(jointLimitsDeg);
    T_base_target = inv_tform(T_world_base) * T_target_world;
    p_tcp = T_base_target(1:3, 4);
    R_tcp = T_base_target(1:3, 1:3);
    p_wrist = p_tcp + R_tcp * [-toolM(1); -toolM(2); -0.040 - toolM(3)];

    qInit = qSeedRad(:)';
    q1 = atan2(p_wrist(2), p_wrist(1));
    r_horiz = hypot(p_wrist(1), p_wrist(2)) - 0.020;
    z_vert  = p_wrist(3) - 0.103;
    L2 = 0.165;
    L3 = 0.165;
    cosBeta = (r_horiz^2 + z_vert^2 - L2^2 - L3^2) / (2 * L2 * L3);
    if abs(cosBeta) <= 1.0
        sinBeta = sqrt(max(0, 1 - cosBeta^2));
        alpha = atan2(r_horiz, z_vert);
        psi   = atan2(L3 * sinBeta, L2 + L3 * cosBeta);
        q2 = alpha - psi;
        theta23 = atan2(L2 * cos(q2) - z_vert, r_horiz - L2 * sin(q2));
        q3 = q2 - theta23;
        q5 = q2 - q3;
        qInit = clampJoints([q1, q2, q3, 0, q5, q1], limRad);
    end

    % Uu tien nghiem gan seed (lien tuc khi jog/MOVL), sau do nghiem giai tich
    candidates = {qSeedRad(:)', qInit};
    qSolRad = qSeedRad(:)';
    isSuccess = false;
    for c = 1:numel(candidates)
        q = candidates{c};
        lambda = 0.015;
        for iter = 1:120
            [~, T_cur] = forwardKinematicsMotoMINI(q, T_world_base, toolM);
            errPos = T_target_world(1:3, 4) - T_cur(1:3, 4);
            errRot = rotm2axangVec_local(T_target_world(1:3, 1:3) * T_cur(1:3, 1:3)');
            if norm(errPos) < 1e-4 && norm(errRot) < 1e-3
                qSolRad = clampJoints(q, limRad);
                isSuccess = true;
                return;
            end
            J = numericJacobianMotoMINI(q, T_world_base, T_cur, toolM);
            dq = (J' * J + (lambda^2) * eye(6)) \ (J' * [errPos; errRot]);
            if norm(dq) > 0.35
                dq = dq * (0.35 / norm(dq));
            end
            q = clampJoints(q + dq', limRad);
        end
        [~, T_cur] = forwardKinematicsMotoMINI(q, T_world_base, toolM);
        if norm(T_target_world(1:3, 4) - T_cur(1:3, 4)) < 1.0e-3 && ...
                norm(rotm2axangVec_local(T_target_world(1:3, 1:3) * T_cur(1:3, 1:3)')) < 0.02
            qSolRad = clampJoints(q, limRad);
            isSuccess = true;
            return;
        end
    end
end

function J = numericJacobianMotoMINI(q, T_world_base, T_cur, toolM)
    J = zeros(6, 6);
    epsVal = 1e-6;
    for i = 1:6
        qPert = q;
        qPert(i) = qPert(i) + epsVal;
        [~, T_p] = forwardKinematicsMotoMINI(qPert, T_world_base, toolM);
        J(1:3, i) = (T_p(1:3, 4) - T_cur(1:3, 4)) / epsVal;
        J(4:6, i) = rotm2axangVec_local(T_p(1:3, 1:3) * T_cur(1:3, 1:3)') / epsVal;
    end
end

function qClamped = clampJoints(q, limRad)
    qClamped = min(max(q(:)', limRad(:, 1)'), limRad(:, 2)');
end
