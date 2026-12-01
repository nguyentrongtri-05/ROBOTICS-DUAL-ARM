function si = singularityInfo(J, info)
% SINGULARITYINFO  Danh gia muc do gan diem ky di cua MotoMINI tu Jacobi va hinh hoc khop.
%   si = singularityInfo(J, info)   (J, info tu jacobianMotoMINI)
%   Ba loai ky di cua robot 6 truc co tay cau:
%     CO TAY : truc R va truc T thang hang (voi quy uoc goc cua mo phong: B ~ +90 deg)
%     KHUYU  : canh tay tren (L->U) va canh tay duoi (U->co tay) thang hang (U ~ 90 deg)
%     VAI    : tam co tay nam tren truc S (robot khong biet quay S theo huong nao)
%   si.wrist, si.elbow : sin goc giua 2 truc / 2 doan tay (0 = ky di, 1 = xa ky di)
%   si.shoulderMM      : khoang cach tam co tay -> truc S (mm)
%   si.det, si.manip (= sqrt(det(J*J'))), si.cond, si.sigmaMin
%   si.level           : 0 = binh thuong, 1 = gan ky di, 2 = ky di
%   si.kind            : 'CO TAY' | 'KHUYU' | 'VAI' | '' (loai gan nhat khi level > 0)
    % Nguong (sin 15 deg / sin 5 deg; 40 mm / 15 mm)
    warnSin = 0.26;  danSin = 0.087;
    warnMM = 40;     danMM = 15;

    zR = info.axes(:, 4);
    zT = info.axes(:, 6);
    si.wrist = norm(cross(zR, zT));

    upper = info.origins(:, 3) - info.origins(:, 2);   % khop L -> khop U
    fore  = info.pWrist - info.origins(:, 3);          % khop U -> tam co tay
    si.elbow = norm(cross(upper / norm(upper), fore / norm(fore)));

    zS = info.axes(:, 1);
    v = info.pWrist - info.origins(:, 1);
    si.shoulderMM = norm(v - dot(v, zS) * zS) * 1000;

    si.det = det(J);
    si.manip = sqrt(max(det(J * J'), 0));
    sv = svd(J);
    si.sigmaMin = sv(end);
    si.cond = sv(1) / max(sv(end), eps);

    % Ti so "do gan" tung loai (>= 1 la cham nguong canh bao)
    ratio = [warnSin / max(si.wrist, eps), warnSin / max(si.elbow, eps), warnMM / max(si.shoulderMM, eps)];
    kinds = {'CO TAY', 'KHUYU', 'VAI'};
    [rMax, k] = max(ratio);
    si.level = 0;
    si.kind = '';
    if rMax >= 1
        si.level = 1;
        si.kind = kinds{k};
        if si.wrist < danSin || si.elbow < danSin || si.shoulderMM < danMM
            si.level = 2;
        end
    end
end
