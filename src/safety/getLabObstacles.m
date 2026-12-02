function obs = getLabObstacles()
    % Vat can dang hop (AABB, m) - khop voi hinh ve trong scene/build3DLabScene.m (v9: 1 bang tai,
    % R1 / R2 doi dien, May PT 2 dau vao sau cuoi bang tai). Thung loai lay tu binGeom.
    % Khay mau & ngan keo May PT di chuyen duoc -> xem world/rackBoxes.m
    cx = 0.22; y1 = -0.12; y2 = 0.12; yFeed = -0.45; yScan = -0.33;
    defs = {
        'Mat ban thi nghiem', [-0.340 -0.570 -0.100], [1.120  0.530 -0.057]
        'Be do R1',           [-0.085 -0.085 -0.060], [0.085  0.085  0.000]
        'Be do R2',           [ 0.355 -0.085 -0.060], [0.525  0.085  0.000]
        'Bang tai',           [cx-0.07 -0.480 -0.060], [cx+0.07  0.160  0.003]
        'Chan cuoi bang tai', [cx-0.065 y2+0.019 0.001], [cx+0.065 y2+0.027 0.031]
        'Cam bien IN#1',      [cx+0.074 y1-0.006 0.000], [cx+0.086 y1+0.006 0.050]
        'Cam bien IN#5',      [cx-0.086 y2-0.006 0.000], [cx-0.074 y2+0.006 0.050]
        'Quet ma (cot)',      [cx+0.083 yScan-0.010 -0.060], [cx+0.103 yScan+0.010 0.092]
        'Quet ma (dau)',      [cx-0.035 yScan-0.015 0.068], [cx+0.103 yScan+0.015 0.092]
        'Pheu cap phoi',      [cx-0.030 yFeed-0.040 0.005], [cx+0.030 yFeed-0.028 0.055]
        'May phan tich',      [-0.120  0.310 -0.060], [0.680  0.490  0.200]
        'Tu dieu khien',      [-0.240 -0.550 -0.060], [-0.020 -0.380 0.180]
        'Cot den bao',        [ 0.995 -0.475 -0.060], [1.045 -0.425 0.330]
        'Vach kinh sau',      [-0.320  0.495 -0.060], [1.100  0.505  0.380]
        'Vach kinh trai',     [-0.325 -0.540 -0.060], [-0.315 0.500  0.380]
        'Vach kinh phai',     [ 1.095 -0.540 -0.060], [1.105  0.500  0.380]
    };
    b = binGeom();
    zT = -0.060 + b.size(3) + 0.003;   % mep tren thanh thung
    for k = 1:size(b.xy, 1)
        c = b.xy(k, :); h = b.size(1:2) / 2; nm = sprintf('Thung loai %d', k);
        defs(end+1, :) = {nm, [c(1)-h(1) c(2)-h(2) -0.060], [c(1)+h(1) c(2)-h(2)+0.004 zT]}; %#ok<AGROW>
        defs(end+1, :) = {nm, [c(1)-h(1) c(2)+h(2)-0.004 -0.060], [c(1)+h(1) c(2)+h(2) zT]}; %#ok<AGROW>
        defs(end+1, :) = {nm, [c(1)-h(1) c(2)-h(2) -0.060], [c(1)-h(1)+0.004 c(2)+h(2) zT]}; %#ok<AGROW>
        defs(end+1, :) = {nm, [c(1)+h(1)-0.004 c(2)-h(2) -0.060], [c(1)+h(1) c(2)+h(2) zT]}; %#ok<AGROW>
    end
    obs = struct('name', defs(:, 1), 'mn', defs(:, 2), 'mx', defs(:, 3));
end
