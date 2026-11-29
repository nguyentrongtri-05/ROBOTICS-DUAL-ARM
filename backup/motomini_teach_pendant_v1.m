function motomini_teach_pendant()
% =========================================================================
% MOTOMINI_TEACH_PENDANT - Mo hinh Phong Thi Nghiem Nho & Teach Pendant 3D
% Tich hop Trinh bien tap & Thong dich ngon ngu YASKAWA INFORM III (.JBI)
%
% Tham khao truc tiep tu cac file URDF/Xacro trong thu muc btl/:
%   - urdf/motomini_macro.xacro
%   - urdf/motomini_workcell.xacro
%   - urdf/moto.urdf
%   - meshes/motomini/visual/*.stl
%
% CAC TINH NANG CHINH:
%   1. Mo hinh 3D Phong Thi Nghiem Nho: 2 Robot Yaskawa MotoMINI (R1 & R2),
%      2 Bang tai chu L, Dia xoay Truc A (EXTA), Khay ong nghiem 6 vi tri
%      (Lab Sample Rack), May phan tich (Analyzer), Tu YRC1000micro, Den thap.
%   2. Teach Pendant chuan Yaskawa JZRCR-YPP21-1:
%      - Chuyen doi R1 / R2, 4 He toa do Jog: JOINT, WORLD/BASE, TOOL, USER#1
%      - Jog Khop (Sliders + Nut -/+) & Jog De-cac 6-DOF (X,Y,Z,Rx,Ry,Rz)
%      - Dong hoc thuan (FK) & Dong hoc nghich (IK) 6-DOF chinh xac theo URDF
%   3. Lap trinh truc tiep bang ngon ngu YASKAWA INFORM III tren Teach Pendant:
%      - Ho tro day du tap lenh INFORM: NOP, END, MOVJ, MOVL, IMOV,
%        DOUT OT#(1..4) ON/OFF, TIMER T=..., EXTA=..., SET/INC I000,
%        *LABEL, JUMP *LABEL IF ..., UF#(1), ROBOT 1 / ROBOT 2, C000xx, P00x.
%      - Nut [TEACH -> INFORM] tu dong chen dong lenh MOVJ/MOVL + toa do hien tai
%        vao code INFORM.
%      - Chay toan bo code [RUN INFORM], chay tung dong [STEP FWD], va
%        Luu/Mo file [.JBI] chuan Yaskawa.
% =========================================================================

    clc; close all;

    %% 1. XAC DINH DUONG DAN THU MUC BTL & MESH STL
    baseDir = fileparts(mfilename('fullpath'));
    if isempty(baseDir)
        baseDir = pwd;
    end
    meshDir = fullfile(baseDir, 'meshes', 'motomini', 'visual');
    jbiFileDefault = fullfile(baseDir, 'LAB_WORKCELL_AUTO.JBI');

    %% 2. THONG SO DONG HOC ROBOT TU URDF (motomini_macro.xacro & moto.urdf)
    S.jointLimitsDeg = [
        -170.0,  170.0;   % Joint 1 (S-Axis): [-2.9670, 2.9670] rad
         -85.0,   90.0;   % Joint 2 (L-Axis): [-1.4835, 1.5707] rad
         -50.0,   90.0;   % Joint 3 (U-Axis): [-0.8726, 1.5707] rad
        -140.0,  140.0;   % Joint 4 (R-Axis): [-2.4434, 2.4434] rad
         -30.0,  210.0;   % Joint 5 (B-Axis): [-0.5235, 3.6651] rad
        -360.0,  360.0    % Joint 6 (T-Axis): [-6.2831, 6.2831] rad
    ];
    S.jointNames = {'S (J1)', 'L (J2)', 'U (J3)', 'R (J4)', 'B (J5)', 'T (J6)'};

    % Vi tri dat Robot 1, Robot 2 va He toa do USER#1 theo motomini_workcell.xacro
    S.T_world_r1 = eye(4);                                                    % R1 tai (0, 0, 0), yaw = 0
    S.T_world_r2 = trvec2tform_local([0.58, 0.14, 0.0]) * rotz_tform(pi/2);   % R2 tai (0.58, 0.14, 0), yaw = 90 deg
    S.T_world_user1 = trvec2tform_local([0.22, 0.0, 0.0]) * rotz_tform(0.523599); % USER#1 xoay 30 deg

    % Trang thai ban dau cua he thong
    S.activeRobot = 1;            % 1: Robot 1 (R1), 2: Robot 2 (R2)
    S.coordMode = 'WORLD';        % 'JOINT', 'WORLD', 'TOOL', 'USER1'
    S.servoOn = true;             % Trang thai Servo ON/OFF
    S.eStop = false;              % Trang thai Dung khan cap E-STOP
    S.isAnimating = false;        % Co bao dang chay chuyen dong
    S.jogSpeedPct = 50;           % Toc do Jog (%)

    % Goc khop hien tai (deg) [J1..J6] cho R1 va R2
    S.qDeg = [
        0, 15, 25, 0, -10, 0;     % R1 initial ready pose
        0, 15, 25, 0, -10, 0      % R2 initial ready pose
    ];
    S.rotaryAngleDeg = 0;         % Goc ban xoay Truc A (EXTA, deg)

    % Trang thai ngoai vi Phong Thi Nghiem & Thanh ghi INFORM
    S.gripOn = [false, false];    % OT#(1): Hut R1, OT#(2): Hut R2
    S.convRun = [false, false];   % OT#(3): Bang tai 1, OT#(4): Bang tai 2
    S.intReg = zeros(1, 20);      % Thanh ghi so nguyen I000 .. I019 cua INFORM
    S.posVarsC = containers.Map('KeyType', 'char', 'ValueType', 'any'); % C000xx (Joint deg)
    S.posVarsP = containers.Map('KeyType', 'char', 'ValueType', 'any'); % P00x (Cartesian XYZ-RPY)
    S.teachCounter = 0;           % Bo dem tu dong sinh bien C000xx / P00x
    S.stepLineIdx = 1;            % Con tro dong lenh khi chay STEP FWD

    S.showSafetyGlass = true;
    S.showFrames = true;
    S.trailR1 = zeros(0, 3);
    S.trailR2 = zeros(0, 3);

    % Phoi mau / Ong nghiem trong phong thi nghiem (Sample Workpiece)
    S.samplePos = [0.22, -0.32, 0.020];
    S.sampleState = 'conv1';      % 'conv1', 'r1_grip', 'rotary', 'r2_grip', 'conv2', 'rack'
    S.rackCount = 0;              % So mau da xep vao khay thi nghiem (0..6)

    % Chuong trinh Yaskawa INFORM III (.JBI) mau cho Phong Thi Nghiem
    S.defaultInformCode = getDefaultInformProgram();

    %% 3. TAO GIAO DIEN TEACH PENDANT + KHONG GIAN 3D PHONG THI NGHIEM
    fig = figure('Name', 'Yaskawa MotoMINI - Small Lab Workcell & INFORM III Teach Pendant', ...
        'NumberTitle', 'off', ...
        'Color', [0.10 0.12 0.16], ...
        'Units', 'normalized', ...
        'Position', [0.015 0.035 0.97 0.91], ...
        'CloseRequestFcn', @onCloseFigure);

    % --- PANEL BEN TRAI: KHONG GIAN 3D PHONG THI NGHIEM (54% chieu rong) ---
    p3D = uipanel('Parent', fig, ...
        'Title', '  MO HINH 3D PHONG THI NGHIEM NHO - YASKAWA MOTOMINI WORKCELL (URDF)  ', ...
        'FontSize', 10, 'FontWeight', 'bold', ...
        'ForegroundColor', [0.40 0.85 1.00], ...
        'BackgroundColor', [0.13 0.15 0.20], ...
        'Units', 'normalized', ...
        'Position', [0.006 0.012 0.540 0.976]);

    ax = axes('Parent', p3D, ...
        'Units', 'normalized', ...
        'Position', [0.04 0.085 0.94 0.89], ...
        'Color', [0.15 0.18 0.23], ...
        'XColor', [0.85 0.85 0.85], ...
        'YColor', [0.85 0.85 0.85], ...
        'ZColor', [0.85 0.85 0.85], ...
        'GridColor', [0.45 0.50 0.58], ...
        'GridAlpha', 0.35);
    hold(ax, 'on');
    grid(ax, 'on');
    axis(ax, 'equal');
    xlabel(ax, 'X World (m)', 'FontWeight', 'bold', 'Color', [1 0.45 0.45]);
    ylabel(ax, 'Y World (m)', 'FontWeight', 'bold', 'Color', [0.45 1 0.45]);
    zlabel(ax, 'Z World (m)', 'FontWeight', 'bold', 'Color', [0.45 0.70 1]);
    xlim(ax, [-0.32, 1.15]);
    ylim(ax, [-0.58, 0.54]);
    zlim(ax, [-0.52, 0.52]);
    view(ax, -38, 26);
    camlight(ax, 'headlight');
    lighting(ax, 'gouraud');
    rotate3d(ax, 'on');

    % Thanh cong cu Camera & Hien thi duoi khung 3D
    uicontrol('Parent', p3D, 'Style', 'pushbutton', 'String', '3D Isometric', ...
        'Units', 'normalized', 'Position', [0.015 0.012 0.15 0.045], ...
        'BackgroundColor', [0.22 0.28 0.38], 'ForegroundColor', 'w', 'FontWeight', 'bold', ...
        'Callback', @(~,~) set(ax, 'View', [-38, 26]));
    uicontrol('Parent', p3D, 'Style', 'pushbutton', 'String', 'Mat Tren (XY)', ...
        'Units', 'normalized', 'Position', [0.175 0.012 0.15 0.045], ...
        'BackgroundColor', [0.22 0.28 0.38], 'ForegroundColor', 'w', 'FontWeight', 'bold', ...
        'Callback', @(~,~) set(ax, 'View', [0, 90]));
    uicontrol('Parent', p3D, 'Style', 'pushbutton', 'String', 'Mat Truoc (XZ)', ...
        'Units', 'normalized', 'Position', [0.335 0.012 0.15 0.045], ...
        'BackgroundColor', [0.22 0.28 0.38], 'ForegroundColor', 'w', 'FontWeight', 'bold', ...
        'Callback', @(~,~) set(ax, 'View', [0, 0]));
    uicontrol('Parent', p3D, 'Style', 'pushbutton', 'String', 'Xoa Vet TCP', ...
        'Units', 'normalized', 'Position', [0.495 0.012 0.14 0.045], ...
        'BackgroundColor', [0.38 0.24 0.24], 'ForegroundColor', 'w', ...
        'Callback', @onClearTrail);

    UI.chkGlass = uicontrol('Parent', p3D, 'Style', 'checkbox', 'String', 'Vach Kinh Lab', ...
        'Value', 1, 'Units', 'normalized', 'Position', [0.65 0.015 0.17 0.04], ...
        'BackgroundColor', [0.13 0.15 0.20], 'ForegroundColor', 'w', ...
        'Callback', @onToggleDisplay);
    UI.chkFrames = uicontrol('Parent', p3D, 'Style', 'checkbox', 'String', 'Truc Toa Do', ...
        'Value', 1, 'Units', 'normalized', 'Position', [0.83 0.015 0.16 0.04], ...
        'BackgroundColor', [0.13 0.15 0.20], 'ForegroundColor', 'w', ...
        'Callback', @onToggleDisplay);

    % --- PANEL BEN PHAI: TEACH PENDANT YASKAWA (44.5% chieu rong) ---
    pTP = uipanel('Parent', fig, ...
        'Title', '  YASKAWA MOTOMINI TEACH PENDANT (JZRCR-YPP21-1 | INFORM III)  ', ...
        'FontSize', 10, 'FontWeight', 'bold', ...
        'ForegroundColor', [1.00 0.85 0.30], ...
        'BackgroundColor', [0.16 0.18 0.22], ...
        'Units', 'normalized', ...
        'Position', [0.552 0.012 0.442 0.976]);

    % =====================================================================
    % A. CUM TRANG THAI, CHON ROBOT, HE TOA DO & AN TOAN (TOP BAR)
    % =====================================================================
    pTop = uipanel('Parent', pTP, 'Title', '1. TRANG THAI HE THONG & CHON CHE DO (MODE / COORD)', ...
        'FontWeight', 'bold', 'ForegroundColor', [0.75 0.90 1.0], ...
        'BackgroundColor', [0.19 0.22 0.27], ...
        'Units', 'normalized', 'Position', [0.012 0.870 0.976 0.125]);

    UI.btnEStop = uicontrol('Parent', pTop, 'Style', 'pushbutton', ...
        'String', 'E-STOP', 'FontSize', 9.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.85 0.12 0.12], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.012 0.52 0.18 0.43], ...
        'Callback', @onToggleEStop);

    UI.btnServo = uicontrol('Parent', pTop, 'Style', 'pushbutton', ...
        'String', 'SERVO: ON', 'FontSize', 9, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.12 0.68 0.28], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.20 0.52 0.20 0.43], ...
        'Callback', @onToggleServo);

    uicontrol('Parent', pTop, 'Style', 'text', 'String', 'ROBOT:', ...
        'BackgroundColor', [0.19 0.22 0.27], 'ForegroundColor', 'w', 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.415 0.56 0.11 0.30]);
    UI.popRobot = uicontrol('Parent', pTop, 'Style', 'popupmenu', ...
        'String', {'ROBOT 1 (R1 - Trai)', 'ROBOT 2 (R2 - Phai)'}, ...
        'Value', 1, 'FontSize', 9, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.12 0.32 0.65], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.525 0.54 0.46 0.39], ...
        'Callback', @onChangeRobot);

    uicontrol('Parent', pTop, 'Style', 'text', 'String', 'COORD:', ...
        'BackgroundColor', [0.19 0.22 0.27], 'ForegroundColor', [1 0.85 0.3], 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.012 0.08 0.11 0.32]);

    coordModes = {'JOINT', 'WORLD', 'TOOL', 'USER1'};
    coordLabels = {'JOINT', 'WORLD/BASE', 'TOOL (TCP)', 'USER#1 (30°)'};
    UI.btnCoord = gobjects(1, 4);
    for k = 1:4
        UI.btnCoord(k) = uicontrol('Parent', pTop, 'Style', 'pushbutton', ...
            'String', coordLabels{k}, 'FontSize', 8, 'FontWeight', 'bold', ...
            'Units', 'normalized', 'Position', [0.125 + (k-1)*0.148, 0.07, 0.142, 0.38], ...
            'Callback', @(~,~) onSelectCoord(coordModes{k}));
    end

    uicontrol('Parent', pTop, 'Style', 'text', 'String', 'SPD:', ...
        'BackgroundColor', [0.19 0.22 0.27], 'ForegroundColor', 'w', 'FontWeight', 'bold', ...
        'Units', 'normalized', 'Position', [0.72 0.08 0.065 0.32]);
    UI.popSpeed = uicontrol('Parent', pTop, 'Style', 'popupmenu', ...
        'String', {'10% Fine', '25% Slow', '50% Med', '100% Fast'}, ...
        'Value', 3, 'FontSize', 8, 'FontWeight', 'bold', ...
        'Units', 'normalized', 'Position', [0.788 0.07 0.198 0.38], ...
        'Callback', @onChangeSpeed);

    % =====================================================================
    % B. MAN HINH LCD GIAM SAT TOA DO & DONG LENH INFORM (LCD DRO)
    % =====================================================================
    pLCD = uipanel('Parent', pTP, 'Title', '2. MAN HINH GIAM SAT TEACH PENDANT (LCD DISPLAY)', ...
        'FontWeight', 'bold', 'ForegroundColor', [0.40 1.00 0.65], ...
        'BackgroundColor', [0.06 0.11 0.09], ...
        'Units', 'normalized', 'Position', [0.012 0.715 0.976 0.150]);

    UI.lblStatus = uicontrol('Parent', pLCD, 'Style', 'text', ...
        'String', '[READY] San sang Jog hoac chay code Yaskawa INFORM III.', ...
        'FontName', 'Consolas', 'FontSize', 8.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.04 0.18 0.11], 'ForegroundColor', [0.35 1.0 0.55], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.012 0.74 0.976 0.24]);

    UI.lblJointDRO = uicontrol('Parent', pLCD, 'Style', 'text', ...
        'String', 'R1 JOINT: S:   0.0° | L:  15.0° | U:  25.0° | R:   0.0° | B: -10.0° | T:   0.0°', ...
        'FontName', 'Consolas', 'FontSize', 8.2, ...
        'BackgroundColor', [0.06 0.11 0.09], 'ForegroundColor', [0.80 0.95 1.0], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.012 0.49 0.976 0.23]);

    UI.lblCartDRO = uicontrol('Parent', pLCD, 'Style', 'text', ...
        'String', 'R1 WORLD: X: 185.0 Y:   0.0 Z: 178.0 mm | Rx: 180.0° Ry:   0.0° Rz:   0.0°', ...
        'FontName', 'Consolas', 'FontSize', 8.2, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.06 0.11 0.09], 'ForegroundColor', [1.0 0.92 0.45], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.012 0.25 0.976 0.23]);

    UI.lblLabDRO = uicontrol('Parent', pLCD, 'Style', 'text', ...
        'String', 'EXTA:   0.0° | OT#1(R1):OFF | OT#2(R2):OFF | I000: 0 | KHAY LAB: 0/6', ...
        'FontName', 'Consolas', 'FontSize', 8.2, ...
        'BackgroundColor', [0.06 0.11 0.09], 'ForegroundColor', [0.95 0.72 0.95], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.012 0.02 0.976 0.22]);

    % =====================================================================
    % C. CUM DIEU KHIEN JOG KHOP & BAN PHIM JOG DE-CAC (MANUAL JOGGING)
    % =====================================================================
    pJog = uipanel('Parent', pTP, 'Title', '3. BAN PHIM JOG KHOP (S-L-U-R-B-T) & JOG DE-CAC (X-Y-Z-Rx-Ry-Rz)', ...
        'FontWeight', 'bold', 'ForegroundColor', [0.75 0.90 1.0], ...
        'BackgroundColor', [0.19 0.22 0.27], ...
        'Units', 'normalized', 'Position', [0.012 0.425 0.976 0.285]);

    % --- Nua ben trai pJog: 6 Sliders Khop + Truc A ---
    UI.sldJoint = gobjects(1, 6);
    UI.edtJoint = gobjects(1, 6);
    for i = 1:6
        yPos = 0.85 - (i-1)*0.138;
        lim = S.jointLimitsDeg(i, :);
        uicontrol('Parent', pJog, 'Style', 'text', ...
            'String', sprintf('%s:', S.jointNames{i}), ...
            'FontSize', 8, 'FontWeight', 'bold', ...
            'BackgroundColor', [0.19 0.22 0.27], 'ForegroundColor', 'w', ...
            'HorizontalAlignment', 'left', ...
            'Units', 'normalized', 'Position', [0.010 yPos 0.095 0.125]);

        uicontrol('Parent', pJog, 'Style', 'pushbutton', 'String', '-', ...
            'FontWeight', 'bold', 'BackgroundColor', [0.28 0.33 0.42], 'ForegroundColor', 'w', ...
            'Units', 'normalized', 'Position', [0.108 yPos 0.045 0.125], ...
            'Callback', @(~,~) onStepJoint(i, -1));

        UI.sldJoint(i) = uicontrol('Parent', pJog, 'Style', 'slider', ...
            'Min', lim(1), 'Max', lim(2), 'Value', S.qDeg(1, i), ...
            'SliderStep', [1/(lim(2)-lim(1)), 10/(lim(2)-lim(1))], ...
            'Units', 'normalized', 'Position', [0.156 yPos 0.235 0.125], ...
            'Callback', @(src,~) onSliderJoint(i, src.Value));

        uicontrol('Parent', pJog, 'Style', 'pushbutton', 'String', '+', ...
            'FontWeight', 'bold', 'BackgroundColor', [0.28 0.33 0.42], 'ForegroundColor', 'w', ...
            'Units', 'normalized', 'Position', [0.395 yPos 0.045 0.125], ...
            'Callback', @(~,~) onStepJoint(i, +1));

        UI.edtJoint(i) = uicontrol('Parent', pJog, 'Style', 'edit', ...
            'String', sprintf('%.1f', S.qDeg(1, i)), 'FontSize', 8, ...
            'BackgroundColor', [0.12 0.14 0.18], 'ForegroundColor', [0.4 1 0.7], ...
            'Units', 'normalized', 'Position', [0.443 yPos 0.082 0.125], ...
            'Callback', @(src,~) onEditJoint(i, src.String));
    end

    % Thanh truot Ban xoay Truc A (EXTA)
    yRot = 0.02;
    uicontrol('Parent', pJog, 'Style', 'text', 'String', 'EXTA(°):', ...
        'FontSize', 8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.19 0.22 0.27], 'ForegroundColor', [1 0.85 0.35], ...
        'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.010 yRot 0.095 0.125]);
    uicontrol('Parent', pJog, 'Style', 'pushbutton', 'String', '-45', ...
        'FontSize', 7.5, 'BackgroundColor', [0.35 0.30 0.20], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.108 yRot 0.045 0.125], ...
        'Callback', @(~,~) onSetRotary(S.rotaryAngleDeg - 45));
    UI.sldRotary = uicontrol('Parent', pJog, 'Style', 'slider', ...
        'Min', -180, 'Max', 180, 'Value', 0, ...
        'Units', 'normalized', 'Position', [0.156 yRot 0.235 0.125], ...
        'Callback', @(src,~) onSetRotary(src.Value));
    uicontrol('Parent', pJog, 'Style', 'pushbutton', 'String', '+45', ...
        'FontSize', 7.5, 'BackgroundColor', [0.35 0.30 0.20], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.395 yRot 0.045 0.125], ...
        'Callback', @(~,~) onSetRotary(S.rotaryAngleDeg + 45));
    UI.edtRotary = uicontrol('Parent', pJog, 'Style', 'edit', 'String', '0.0', ...
        'FontSize', 8, 'BackgroundColor', [0.12 0.14 0.18], 'ForegroundColor', [1 0.85 0.35], ...
        'Units', 'normalized', 'Position', [0.443 yRot 0.082 0.125], ...
        'Callback', @(src,~) onSetRotary(str2double(src.String)));

    % --- Nua ben phai pJog: 12 Phim Jog De-cac + Ngoai vi I/O ---
    cartAxes = {'X', 'Y', 'Z', 'Rx', 'Ry', 'Rz'};
    cartColors = {[0.70 0.22 0.22], [0.20 0.55 0.28], [0.20 0.38 0.72], ...
                  [0.55 0.32 0.20], [0.25 0.48 0.42], [0.42 0.28 0.62]};
    for c = 1:6
        rowIdx = mod(c-1, 3);
        colIdx = floor((c-1)/3);
        xBase = 0.540 + colIdx * 0.225;
        yBase = 0.78 - rowIdx * 0.19;

        uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
            'String', [cartAxes{c}, '-'], 'FontSize', 8.5, 'FontWeight', 'bold', ...
            'BackgroundColor', cartColors{c}, 'ForegroundColor', 'w', ...
            'Units', 'normalized', 'Position', [xBase, yBase, 0.102, 0.17], ...
            'Callback', @(~,~) onCartesianJog(c, -1));

        uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
            'String', [cartAxes{c}, '+'], 'FontSize', 8.5, 'FontWeight', 'bold', ...
            'BackgroundColor', cartColors{c}, 'ForegroundColor', 'w', ...
            'Units', 'normalized', 'Position', [xBase + 0.106, yBase, 0.102, 0.17], ...
            'Callback', @(~,~) onCartesianJog(c, +1));
    end

    % Cum nut I/O Ngoai vi & Home (duoi cung ben phai pJog)
    UI.btnGrip = uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
        'String', 'OT#1 HUT: OFF', 'FontSize', 7.8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.35 0.35 0.40], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.540 0.20 0.21 0.16], ...
        'Callback', @onToggleGripper);

    uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
        'String', 'HOME POS', 'FontSize', 7.8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.28 0.42 0.58], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.765 0.20 0.215 0.16], ...
        'Callback', @onGoHome);

    uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
        'String', 'Bang Tai 1+', 'FontSize', 7.8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.14 0.52 0.32], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.540 0.02 0.14 0.16], ...
        'Callback', @(~,~) onStepConveyor(1));

    uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
        'String', 'Bang Tai 2+', 'FontSize', 7.8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.10 0.45 0.55], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.690 0.02 0.14 0.16], ...
        'Callback', @(~,~) onStepConveyor(2));

    uicontrol('Parent', pJog, 'Style', 'pushbutton', ...
        'String', 'Cap Phoi', 'FontSize', 7.8, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.55 0.38 0.18], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.840 0.02 0.14 0.16], ...
        'Callback', @onResetSample);

    % =====================================================================
    % D. TRINH BIEN TAP & THUC THI NGON NGU YASKAWA INFORM III (.JBI)
    % =====================================================================
    pInform = uipanel('Parent', pTP, ...
        'Title', '4. LAP TRINH TRUC TIEP NGON NGU YASKAWA INFORM III (JOB EDITOR .JBI)', ...
        'FontWeight', 'bold', 'ForegroundColor', [1.00 0.85 0.35], ...
        'BackgroundColor', [0.15 0.17 0.22], ...
        'Units', 'normalized', 'Position', [0.012 0.010 0.976 0.410]);

    % Thanh cong cu chen lenh nhanh (Teach-to-INFORM Toolbar)
    uicontrol('Parent', pInform, 'Style', 'text', 'String', 'Chen nhanh:', ...
        'BackgroundColor', [0.15 0.17 0.22], 'ForegroundColor', [0.8 0.9 1], 'FontSize', 8, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.012 0.885 0.13 0.09]);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', '+ MOVJ (Hien tai)', ...
        'FontSize', 7.8, 'FontWeight', 'bold', 'BackgroundColor', [0.18 0.48 0.72], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.145 0.885 0.19 0.098], ...
        'Callback', @(~,~) onInsertInformPose('MOVJ'));

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', '+ MOVL (Hien tai)', ...
        'FontSize', 7.8, 'FontWeight', 'bold', 'BackgroundColor', [0.16 0.58 0.45], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.342 0.885 0.19 0.098], ...
        'Callback', @(~,~) onInsertInformPose('MOVL'));

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', '+ DOUT OT#', ...
        'FontSize', 7.8, 'FontWeight', 'bold', 'BackgroundColor', [0.48 0.35 0.62], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.540 0.885 0.14 0.098], ...
        'Callback', @onInsertInformDOUT);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', '+ TIMER', ...
        'FontSize', 7.8, 'FontWeight', 'bold', 'BackgroundColor', [0.45 0.42 0.22], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.688 0.885 0.12 0.098], ...
        'Callback', @onInsertInformTimer);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', 'Mau Lab .JBI', ...
        'FontSize', 7.8, 'FontWeight', 'bold', 'BackgroundColor', [0.32 0.36 0.44], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.816 0.885 0.17 0.098], ...
        'Callback', @onLoadDefaultInform);

    % Khung soan thao code Yaskawa INFORM III (Multiline Edit Box)
    UI.edtInform = uicontrol('Parent', pInform, 'Style', 'edit', ...
        'Max', 200, 'Min', 0, ...
        'String', S.defaultInformCode, ...
        'FontName', 'Consolas', 'FontSize', 9, ...
        'BackgroundColor', [0.08 0.10 0.13], ...
        'ForegroundColor', [0.88 0.96 0.88], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.012 0.155 0.976 0.715]);

    % Thanh hien thi dong lenh INFORM dang thuc thi
    UI.lblExecLine = uicontrol('Parent', pInform, 'Style', 'text', ...
        'String', 'LINE [000]: NOP  (San sang dich va chay code Yaskawa INFORM III)', ...
        'FontName', 'Consolas', 'FontSize', 8.2, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.10 0.20 0.28], 'ForegroundColor', [0.45 0.90 1.0], ...
        'HorizontalAlignment', 'left', ...
        'Units', 'normalized', 'Position', [0.012 0.088 0.976 0.062]);

    % Cac nut Dieu khien Thuc thi INFORM (RUN / STEP FWD / STOP / SAVE .JBI / LOAD .JBI)
    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', 'RUN INFORM (START)', ...
        'FontSize', 8.5, 'FontWeight', 'bold', 'BackgroundColor', [0.14 0.68 0.32], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.012 0.010 0.27 0.072], ...
        'Callback', @onRunInformProgram);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', 'STEP FWD (1 Dong)', ...
        'FontSize', 8, 'FontWeight', 'bold', 'BackgroundColor', [0.20 0.52 0.72], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.290 0.010 0.22 0.072], ...
        'Callback', @onStepInformLine);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', 'HOLD / STOP', ...
        'FontSize', 8, 'FontWeight', 'bold', 'BackgroundColor', [0.75 0.25 0.20], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.518 0.010 0.15 0.072], ...
        'Callback', @onHoldInform);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', 'SAVE .JBI', ...
        'FontSize', 8, 'FontWeight', 'bold', 'BackgroundColor', [0.35 0.40 0.50], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.676 0.010 0.15 0.072], ...
        'Callback', @onSaveJBIFile);

    uicontrol('Parent', pInform, 'Style', 'pushbutton', 'String', 'LOAD .JBI', ...
        'FontSize', 8, 'FontWeight', 'bold', 'BackgroundColor', [0.35 0.40 0.50], 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', [0.834 0.010 0.154 0.072], ...
        'Callback', @onLoadJBIFile);

    %% 4. DUNG MO HINH 3D PHONG THI NGHIEM VA 2 ROBOT TU STL MESHES
    G = build3DLabScene(ax, meshDir, S);

    % Luu san file LAB_WORKCELL_AUTO.JBI ra thu muc btl\ neu chua co
    if ~isfile(jbiFileDefault)
        writeLinesToFile(jbiFileDefault, S.defaultInformCode);
    end

    updateCoordButtons();
    updateAll();

    % =====================================================================
    % CAC HAM CALLBACK & XU LY TREN TEACH PENDANT (NESTED FUNCTIONS)
    % =====================================================================

    function onCloseFigure(~, ~)
        S.isAnimating = false;
        delete(fig);
    end

    function setStatus(msg, level)
        if ~isvalid(fig), return; end
        UI.lblStatus.String = msg;
        switch level
            case 'ok'
                UI.lblStatus.ForegroundColor = [0.35 1.0 0.55];
                UI.lblStatus.BackgroundColor = [0.04 0.18 0.11];
            case 'warn'
                UI.lblStatus.ForegroundColor = [1.0 0.88 0.30];
                UI.lblStatus.BackgroundColor = [0.24 0.18 0.05];
            case 'err'
                UI.lblStatus.ForegroundColor = [1.0 0.40 0.40];
                UI.lblStatus.BackgroundColor = [0.28 0.06 0.06];
        end
    end

    function ok = checkReady()
        ok = false;
        if S.eStop
            setStatus('[E-STOP ACTIVE] He thong dang DUNG KHAN CAP! Nhan E-STOP de mo khoa.', 'err');
            return;
        end
        if ~S.servoOn
            setStatus('[SERVO OFF] Vui long bat SERVO ON truoc khi dieu khien robot!', 'warn');
            return;
        end
        ok = true;
    end

    function onToggleEStop(~, ~)
        S.eStop = ~S.eStop;
        if S.eStop
            S.isAnimating = false;
            S.servoOn = false;
            UI.btnEStop.String = 'RESET E-STOP';
            UI.btnEStop.BackgroundColor = [1.0 0.35 0.0];
            UI.btnServo.String = 'SERVO: OFF';
            UI.btnServo.BackgroundColor = [0.45 0.45 0.45];
            setStatus('[EMERGENCY STOP] Da ngat Servo va dung chuong trinh INFORM!', 'err');
        else
            UI.btnEStop.String = 'E-STOP';
            UI.btnEStop.BackgroundColor = [0.85 0.12 0.12];
            setStatus('[E-STOP CLEARED] Hay nhan SERVO ON de tiep tuc.', 'warn');
        end
        updateAll();
    end

    function onToggleServo(~, ~)
        if S.eStop
            setStatus('[LOCKED] Phai nha nut E-STOP truoc khi bat Servo!', 'err');
            return;
        end
        S.servoOn = ~S.servoOn;
        if S.servoOn
            UI.btnServo.String = 'SERVO: ON';
            UI.btnServo.BackgroundColor = [0.12 0.68 0.28];
            setStatus('[SERVO ON] Dong co 2 Robot da kich hoat.', 'ok');
        else
            S.isAnimating = false;
            UI.btnServo.String = 'SERVO: OFF';
            UI.btnServo.BackgroundColor = [0.45 0.45 0.45];
            setStatus('[SERVO OFF] Da ngat cap nguon Servo.', 'warn');
        end
        updateAll();
    end

    function onChangeRobot(src, ~)
        S.activeRobot = src.Value;
        setStatus(sprintf('[SWITCH ROBOT] Dang dieu khien ROBOT %d (R%d).', S.activeRobot, S.activeRobot), 'ok');
        updateAll();
    end

    function onSelectCoord(modeStr)
        S.coordMode = modeStr;
        updateCoordButtons();
        setStatus(sprintf('[COORD MODE] Chuyen he toa do Jog sang: %s', modeStr), 'ok');
        updateAll();
    end

    function updateCoordButtons()
        modes = {'JOINT', 'WORLD', 'TOOL', 'USER1'};
        for idx = 1:4
            if strcmp(S.coordMode, modes{idx})
                UI.btnCoord(idx).BackgroundColor = [0.92 0.58 0.12];
                UI.btnCoord(idx).ForegroundColor = 'k';
            else
                UI.btnCoord(idx).BackgroundColor = [0.26 0.30 0.38];
                UI.btnCoord(idx).ForegroundColor = 'w';
            end
        end
    end

    function onChangeSpeed(src, ~)
        spds = [10, 25, 50, 100];
        S.jogSpeedPct = spds(src.Value);
        setStatus(sprintf('[SPEED] Toc do Jog dat tai %d%%.', S.jogSpeedPct), 'ok');
    end

    function onToggleDisplay(~, ~)
        S.showSafetyGlass = logical(UI.chkGlass.Value);
        S.showFrames = logical(UI.chkFrames.Value);
        updateAll();
    end

    function onClearTrail(~, ~)
        S.trailR1 = zeros(0, 3);
        S.trailR2 = zeros(0, 3);
        set(G.hTrailR1, 'XData', nan, 'YData', nan, 'ZData', nan);
        set(G.hTrailR2, 'XData', nan, 'YData', nan, 'ZData', nan);
        setStatus('[TRAIL] Da xoa vet quy dao 3D.', 'ok');
    end

    % --- DIEU KHIEN JOG KHOP ---
    function onSliderJoint(jIdx, val)
        if ~checkReady()
            UI.sldJoint(jIdx).Value = S.qDeg(S.activeRobot, jIdx);
            return;
        end
        lim = S.jointLimitsDeg(jIdx, :);
        S.qDeg(S.activeRobot, jIdx) = min(max(val, lim(1)), lim(2));
        updateAll();
    end

    function onStepJoint(jIdx, dirSign)
        if ~checkReady(), return; end
        stepDeg = 10.0 * (S.jogSpeedPct / 100.0);
        lim = S.jointLimitsDeg(jIdx, :);
        newVal = S.qDeg(S.activeRobot, jIdx) + dirSign * stepDeg;
        S.qDeg(S.activeRobot, jIdx) = min(max(newVal, lim(1)), lim(2));
        updateAll();
    end

    function onEditJoint(jIdx, strVal)
        if ~checkReady()
            UI.edtJoint(jIdx).String = sprintf('%.1f', S.qDeg(S.activeRobot, jIdx));
            return;
        end
        val = str2double(strVal);
        if isnan(val)
            UI.edtJoint(jIdx).String = sprintf('%.1f', S.qDeg(S.activeRobot, jIdx));
            return;
        end
        lim = S.jointLimitsDeg(jIdx, :);
        S.qDeg(S.activeRobot, jIdx) = min(max(val, lim(1)), lim(2));
        updateAll();
    end

    function onSetRotary(val)
        if isnan(val), return; end
        oldAng = S.rotaryAngleDeg;
        newAng = min(max(val, -180), 180);
        S.rotaryAngleDeg = newAng;
        if strcmp(S.sampleState, 'rotary')
            pCenter = [0.22, 0.26];
            relVec = S.samplePos(1:2) - pCenter;
            dAng = deg2rad(newAng - oldAng);
            R2d = [cos(dAng), -sin(dAng); sin(dAng), cos(dAng)];
            S.samplePos(1:2) = pCenter + (R2d * relVec')';
        end
        updateAll();
    end

    % --- DIEU KHIEN JOG DE-CAC (WORLD / TOOL / USER#1) ---
    function onCartesianJog(axisIdx, dirSign)
        if ~checkReady(), return; end
        rIdx = S.activeRobot;
        qCurRad = deg2rad(S.qDeg(rIdx, :));
        [~, T_world_tcp] = forwardKinematicsMotoMINI(qCurRad, getRobotBaseTform(rIdx));

        stepTrans = 0.020 * (S.jogSpeedPct / 100.0);
        stepRot   = deg2rad(10.0 * (S.jogSpeedPct / 100.0));

        dPos = [0; 0; 0];
        dRot = [0; 0; 0];
        if axisIdx <= 3
            dPos(axisIdx) = dirSign * stepTrans;
        else
            dRot(axisIdx - 3) = dirSign * stepRot;
        end

        dR = rpy2rotm_local(dRot(1), dRot(2), dRot(3));
        T_target = T_world_tcp;

        switch S.coordMode
            case {'WORLD', 'JOINT'}
                T_target(1:3, 4) = T_world_tcp(1:3, 4) + dPos;
                T_target(1:3, 1:3) = dR * T_world_tcp(1:3, 1:3);
            case 'TOOL'
                T_delta_tool = eye(4);
                T_delta_tool(1:3, 1:3) = dR;
                T_delta_tool(1:3, 4) = dPos;
                T_target = T_world_tcp * T_delta_tool;
            case 'USER1'
                R_u1 = S.T_world_user1(1:3, 1:3);
                T_target(1:3, 4) = T_world_tcp(1:3, 4) + R_u1 * dPos;
                T_target(1:3, 1:3) = (R_u1 * dR * R_u1') * T_world_tcp(1:3, 1:3);
        end

        [qSolRad, isOk] = solveIKMotoMINI(T_target, qCurRad, getRobotBaseTform(rIdx), S.jointLimitsDeg);
        if isOk
            S.qDeg(rIdx, :) = rad2deg(qSolRad);
            setStatus(sprintf('[JOG %s] R%d -> (%.1f, %.1f, %.1f) mm', ...
                S.coordMode, rIdx, T_target(1,4)*1000, T_target(2,4)*1000, T_target(3,4)*1000), 'ok');
            updateAll();
        else
            setStatus('[IK WARNING] Diem Jog vuot qua tam voi (350mm) hoac gioi han khop!', 'warn');
        end
    end

    % --- NGOAI VI PHONG THI NGHIEM ---
    function onToggleGripper(~, ~)
        if ~checkReady(), return; end
        rIdx = S.activeRobot;
        S.gripOn(rIdx) = ~S.gripOn(rIdx);
        handleGripperLogic(rIdx);
        updateAll();
    end

    function handleGripperLogic(rIdx)
        [~, T_tcp] = forwardKinematicsMotoMINI(deg2rad(S.qDeg(rIdx, :)), getRobotBaseTform(rIdx));
        pTcp = T_tcp(1:3, 4)';
        if S.gripOn(rIdx)
            if norm(pTcp - S.samplePos) < 0.068
                if rIdx == 1
                    S.sampleState = 'r1_grip';
                else
                    S.sampleState = 'r2_grip';
                end
                setStatus(sprintf('[DOUT OT#(%d) ON] R%d da hut dinh mau thi nghiem!', rIdx, rIdx), 'ok');
            else
                setStatus(sprintf('[DOUT OT#(%d) ON] R%d bat van hut chan khong.', rIdx, rIdx), 'ok');
            end
        else
            if (rIdx == 1 && strcmp(S.sampleState, 'r1_grip')) || ...
               (rIdx == 2 && strcmp(S.sampleState, 'r2_grip'))
                dropPos = pTcp - [0, 0, 0.015];
                dropPos(3) = max(dropPos(3), 0.020);
                S.samplePos = dropPos;

                if norm(dropPos(1:2) - [0.22, 0.26]) <= 0.095
                    S.sampleState = 'rotary';
                    S.samplePos(3) = 0.022;
                    setStatus('[DOUT OFF] Da dat mau len Dia xoay Truc A!', 'ok');
                elseif dropPos(1) >= 0.32 && dropPos(1) <= 0.95 && abs(dropPos(2) - 0.26) <= 0.085
                    S.sampleState = 'conv2';
                    S.samplePos(3) = 0.022;
                    setStatus('[DOUT OFF] Da dat mau len Bang tai 2!', 'ok');
                elseif dropPos(1) >= 0.68 && dropPos(1) <= 0.88 && abs(dropPos(2) - (-0.02)) <= 0.095
                    S.sampleState = 'rack';
                    S.rackCount = mod(S.rackCount, 6) + 1;
                    S.samplePos = getRackSlotPos(S.rackCount);
                    setStatus(sprintf('[LAB RACK] Da xep mau vao Khay Xet Nghiem (%d/6)!', S.rackCount), 'ok');
                else
                    S.sampleState = 'conv1';
                    S.samplePos(3) = 0.022;
                    setStatus('[DOUT OFF] Da nha mau.', 'ok');
                end
            end
        end
    end

    function onStepConveyor(convIdx)
        if convIdx == 1 && strcmp(S.sampleState, 'conv1')
            S.samplePos(2) = min(S.samplePos(2) + 0.04, 0.10);
            setStatus(sprintf('[CONVEYOR 1] Mau dich chuyen toi Y = %.0f mm.', S.samplePos(2)*1000), 'ok');
        elseif convIdx == 2 && strcmp(S.sampleState, 'conv2')
            S.samplePos(1) = min(S.samplePos(1) + 0.05, 0.90);
            setStatus(sprintf('[CONVEYOR 2] Mau dich chuyen toi X = %.0f mm.', S.samplePos(1)*1000), 'ok');
        else
            setStatus(sprintf('[CONVEYOR %d] Bang tai chay.', convIdx), 'warn');
        end
        updateAll();
    end

    function onResetSample(~, ~)
        S.samplePos = [0.22, -0.32, 0.022];
        S.sampleState = 'conv1';
        S.gripOn = [false, false];
        setStatus('[SAMPLE SPAWN] Da cap phoi mau moi tai dau Bang tai 1.', 'ok');
        updateAll();
    end

    function onGoHome(~, ~)
        if ~checkReady(), return; end
        animateRobotMotion(S.activeRobot, S.qDeg(S.activeRobot, :), [0, 15, 25, 0, -10, 0], 'MOVJ', 14);
        setStatus(sprintf('[HOME] R%d da ve vi tri Home Ready.', S.activeRobot), 'ok');
    end

    % =====================================================================
    % TRINH BIEN TAP & THONG DICH NGON NGU YASKAWA INFORM III (.JBI)
    % =====================================================================

    function onInsertInformPose(cmdStr)
        % Tu dong lay tu the hien tai cua Robot dang chon va chen lenh INFORM
        rIdx = S.activeRobot;
        q = S.qDeg(rIdx, :);
        S.teachCounter = S.teachCounter + 1;
        cName = sprintf('C%05d', S.teachCounter + 20);

        posLine = sprintf('%s=%.1f,%.1f,%.1f,%.1f,%.1f,%.1f', ...
            cName, q(1), q(2), q(3), q(4), q(5), q(6));
        if strcmp(cmdStr, 'MOVJ')
            insLine = sprintf('MOVJ %s VJ=%d.00', cName, S.jogSpeedPct);
        else
            insLine = sprintf('MOVL %s V=%.1f', cName, 300 * (S.jogSpeedPct/100));
        end
        robotComment = sprintf(''' [TEACH R%d]', rIdx);
        rSwitch = sprintf('SETROBOT %d', rIdx);

        insertLinesIntoInformEditor({posLine}, {robotComment, rSwitch, insLine});
        setStatus(sprintf('[TEACH -> INFORM] Da chen %s (%s) cho R%d vao code INFORM!', cmdStr, cName, rIdx), 'ok');
    end

    function onInsertInformDOUT(~, ~)
        rIdx = S.activeRobot;
        stateStr = 'ON';
        if S.gripOn(rIdx), stateStr = 'OFF'; end
        insLine = sprintf('DOUT OT#(%d) %s', rIdx, stateStr);
        insertLinesIntoInformEditor({}, {insLine});
        setStatus(sprintf('[TEACH -> INFORM] Da chen lenh: %s', insLine), 'ok');
    end

    function onInsertInformTimer(~, ~)
        insertLinesIntoInformEditor({}, {'TIMER T=0.30'});
        setStatus('[TEACH -> INFORM] Da chen lenh: TIMER T=0.30', 'ok');
    end

    function insertLinesIntoInformEditor(posLinesCell, cmdLinesCell)
        rawLines = cellstr(UI.edtInform.String);
        % Tim vi tri NOP va END de chen Position Variable (truoc NOP) va Command (truoc END)
        nopIdx = find(strcmpi(strtrim(rawLines), 'NOP'), 1, 'first');
        endIdx = find(strcmpi(strtrim(rawLines), 'END'), 1, 'last');

        if isempty(nopIdx)
            rawLines = [posLinesCell(:); rawLines(:); cmdLinesCell(:)];
        else
            beforeNop = rawLines(1:nopIdx-1);
            if isempty(endIdx) || endIdx <= nopIdx
                bodyPart = rawLines(nopIdx:end);
                rawLines = [beforeNop(:); posLinesCell(:); bodyPart(:); cmdLinesCell(:); {'END'}];
            else
                bodyPart = rawLines(nopIdx:endIdx-1);
                afterEnd = rawLines(endIdx:end);
                rawLines = [beforeNop(:); posLinesCell(:); bodyPart(:); cmdLinesCell(:); afterEnd(:)];
            end
        end
        UI.edtInform.String = rawLines;
    end

    function onLoadDefaultInform(~, ~)
        UI.edtInform.String = getDefaultInformProgram();
        S.stepLineIdx = 1;
        setStatus('[INFORM RESET] Da nap lai chuong trinh INFORM III mau cua Phong Thi Nghiem.', 'ok');
    end

    function onHoldInform(~, ~)
        S.isAnimating = false;
        setStatus('[HOLD] Da tam dung chuong trinh INFORM III.', 'warn');
    end

    function onSaveJBIFile(~, ~)
        [fName, fPath] = uiputfile({'*.JBI;*.jbi', 'Yaskawa INFORM Job (*.JBI)'}, ...
            'Luu file Yaskawa INFORM (.JBI)', jbiFileDefault);
        if isequal(fName, 0), return; end
        fullPath = fullfile(fPath, fName);
        lines = cellstr(UI.edtInform.String);
        writeLinesToFile(fullPath, lines);
        setStatus(['[SAVED .JBI] Da luu chuong trinh INFORM tai: ', fName], 'ok');
    end

    function onLoadJBIFile(~, ~)
        [fName, fPath] = uigetfile({'*.JBI;*.jbi;*.txt', 'Yaskawa INFORM Job (*.JBI)'}, ...
            'Mo file Yaskawa INFORM (.JBI)', baseDir);
        if isequal(fName, 0), return; end
        fullPath = fullfile(fPath, fName);
        fid = fopen(fullPath, 'r', 'n', 'UTF-8');
        if fid == -1
            setStatus('[ERROR] Khong the doc file .JBI!', 'err');
            return;
        end
        c = textscan(fid, '%s', 'Delimiter', '\n', 'Whitespace', '');
        fclose(fid);
        UI.edtInform.String = c{1};
        S.stepLineIdx = 1;
        setStatus(['[LOADED .JBI] Da nap file: ', fName], 'ok');
    end

    % --- PARSE VA CHAY TOAN BO CHUONG TRINH INFORM III ---
    function onRunInformProgram(~, ~)
        if ~checkReady() || S.isAnimating, return; end
        S.isAnimating = true;
        rawLines = cellstr(UI.edtInform.String);

        [execLines, labelMap] = preprocessInformLines(rawLines);
        if isempty(execLines)
            S.isAnimating = false;
            setStatus('[INFORM ERROR] Chuong trinh INFORM trong!', 'err');
            return;
        end

        setStatus('[INFORM RUNNING] Dang chay chuong trinh Yaskawa INFORM III...', 'ok');
        pc = 1;
        maxInstructions = 500;
        execCount = 0;
        activeFrame = 'WORLD'; % 'WORLD' hoac 'USER1'

        while pc >= 1 && pc <= length(execLines) && execCount < maxInstructions
            if ~isvalid(fig) || ~S.isAnimating || S.eStop || ~S.servoOn
                break;
            end
            execCount = execCount + 1;
            lineStr = execLines{pc};
            UI.lblExecLine.String = sprintf('LINE [%03d]: %s', pc, lineStr);
            drawnow limitrate;

            [nextPc, activeFrame, stopFlag] = executeSingleInformInstruction(lineStr, pc, labelMap, activeFrame);
            if stopFlag
                break;
            end
            pc = nextPc;
        end

        S.isAnimating = false;
        if isvalid(fig) && ~S.eStop
            setStatus('[INFORM END] Da hoan thanh chuong trinh Yaskawa INFORM III!', 'ok');
        end
    end

    % --- CHAY TUNG DONG LENH INFORM (INTERLOCK + STEP FWD) ---
    function onStepInformLine(~, ~)
        if ~checkReady() || S.isAnimating, return; end
        rawLines = cellstr(UI.edtInform.String);
        [execLines, labelMap] = preprocessInformLines(rawLines);
        if isempty(execLines), return; end

        if S.stepLineIdx > length(execLines) || S.stepLineIdx < 1
            S.stepLineIdx = 1;
        end

        S.isAnimating = true;
        lineStr = execLines{S.stepLineIdx};
        UI.lblExecLine.String = sprintf('STEP [%03d/%03d]: %s', S.stepLineIdx, length(execLines), lineStr);
        setStatus(sprintf('[STEP FWD] Thuc thi dong %d: %s', S.stepLineIdx, lineStr), 'ok');

        [nextPc, ~, stopFlag] = executeSingleInformInstruction(lineStr, S.stepLineIdx, labelMap, S.coordMode);
        if stopFlag || nextPc > length(execLines)
            S.stepLineIdx = 1;
            setStatus('[STEP END] Da toi cuoi chuong trinh (END). Reset ve dong 1.', 'ok');
        else
            S.stepLineIdx = nextPc;
        end
        S.isAnimating = false;
    end

    % --- BO TIEN XU LY & NAP BIEN VI TRI C000xx / P00x / NHAN *LABEL ---
    function [execLines, labelMap] = preprocessInformLines(rawLines)
        execLines = {};
        labelMap = containers.Map('KeyType', 'char', 'ValueType', 'double');

        for idx = 1:length(rawLines)
            lin = strtrim(rawLines{idx});
            if isempty(lin), continue; end

            % Bo qua comment bat dau bang ' hoac // (tru //POS, //INST)
            if startsWith(lin, '''') || startsWith(lin, '//') || startsWith(lin, '/')
                continue;
            end

            % Kiem tra khai bao bien khop C000xx = J1,J2,J3,J4,J5,J6
            tokC = regexp(lin, '^(C\d+)\s*=\s*([-\d\.,\s]+)$', 'tokens', 'once', 'ignorecase');
            if ~isempty(tokC)
                varName = upper(strtrim(tokC{1}));
                vals = str2num(strrep(tokC{2}, ',', ' ')); %#ok<ST2NM>
                if numel(vals) >= 6
                    S.posVarsC(varName) = vals(1:6);
                end
                continue;
            end

            % Kiem tra khai bao bien De-cac P00x = X,Y,Z,Rx,Ry,Rz (mm, deg)
            tokP = regexp(lin, '^(P\d+)\s*=\s*([-\d\.,\s]+)$', 'tokens', 'once', 'ignorecase');
            if ~isempty(tokP)
                varName = upper(strtrim(tokP{1}));
                vals = str2num(strrep(tokP{2}, ',', ' ')); %#ok<ST2NM>
                if numel(vals) >= 3
                    if numel(vals) < 6
                        vals = [vals(1:3), 180, 0, 0];
                    end
                    S.posVarsP(varName) = vals(1:6);
                end
                continue;
            end

            % Dua dong lenh thuc thi vao danh sach
            execLines{end+1} = lin; %#ok<AGROW>
            if startsWith(lin, '*')
                lblName = upper(strtrim(lin));
                labelMap(lblName) = length(execLines);
            end
        end
    end

    % --- BO THONG DICH THUC THI 1 DONG LENH YASKAWA INFORM III ---
    function [nextPc, activeFrame, stopFlag] = executeSingleInformInstruction(lin, pc, labelMap, activeFrame)
        nextPc = pc + 1;
        stopFlag = false;
        uLin = upper(strtrim(lin));

        % 1. NOP / *LABEL
        if strcmp(uLin, 'NOP') || startsWith(uLin, '*')
            pause(0.04);
            return;
        end

        % 2. END
        if strcmp(uLin, 'END')
            stopFlag = true;
            return;
        end

        % 3. CHON ROBOT: SETROBOT 1 / SETROBOT 2 / ROBOT 1 / ROBOT 2
        tokRob = regexp(uLin, '^(?:SETROBOT|ROBOT)\s+(\d+)', 'tokens', 'once');
        if ~isempty(tokRob)
            rId = str2double(tokRob{1});
            if rId == 1 || rId == 2
                S.activeRobot = rId;
                UI.popRobot.Value = rId;
                updateAll();
            end
            return;
        end

        % 4. CHON HE TOA DO: UF#(1) / FRAME USER#1 / FRAME WORLD / FRAME BASE
        if startsWith(uLin, 'UF#(1)') || contains(uLin, 'FRAME USER')
            activeFrame = 'USER1';
            onSelectCoord('USER1');
            return;
        elseif startsWith(uLin, 'UF#(0)') || contains(uLin, 'FRAME WORLD') || contains(uLin, 'FRAME BASE')
            activeFrame = 'WORLD';
            onSelectCoord('WORLD');
            return;
        end

        % 5. TIMER T=x.xx
        tokTim = regexp(uLin, '^TIMER\s+T\s*=\s*([\d\.]+)', 'tokens', 'once');
        if ~isempty(tokTim)
            tSec = min(max(str2double(tokTim{1}), 0.02), 5.0);
            pause(tSec);
            return;
        end

        % 6. DOUT OT#(n) ON/OFF
        tokDout = regexp(uLin, '^DOUT\s+OT#\((\d+)\)\s+(ON|OFF)', 'tokens', 'once');
        if ~isempty(tokDout)
            otNum = str2double(tokDout{1});
            isOn  = strcmp(tokDout{2}, 'ON');
            executeInformDOUT(otNum, isOn);
            return;
        end

        % 7. PULSE OT#(n)
        tokPulse = regexp(uLin, '^PULSE\s+OT#\((\d+)\)', 'tokens', 'once');
        if ~isempty(tokPulse)
            otNum = str2double(tokPulse{1});
            if otNum == 5
                onResetSample([], []);
            else
                executeInformDOUT(otNum, true);
            end
            return;
        end

        % 8. QUAY BAN XOAY TRUC A: EXTA=angle hoac ROTATE_A angle
        tokExt = regexp(uLin, '^(?:MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A\s*)([-\d\.]+)', 'tokens', 'once');
        if ~isempty(tokExt)
            angGoal = str2double(tokExt{1});
            if ~isnan(angGoal)
                animateRotaryTable(S.rotaryAngleDeg, angGoal, 16);
            end
            return;
        end

        % 9. THANH GHI SO NGUYEN: SET I000 val / INC I000 / DEC I000
        tokSetI = regexp(uLin, '^SET\s+I(\d+)\s+([-\d]+)', 'tokens', 'once');
        if ~isempty(tokSetI)
            idx = str2double(tokSetI{1}) + 1;
            if idx >= 1 && idx <= numel(S.intReg)
                S.intReg(idx) = str2double(tokSetI{2});
                updateAll();
            end
            return;
        end
        tokIncI = regexp(uLin, '^(INC|DEC)\s+I(\d+)', 'tokens', 'once');
        if ~isempty(tokIncI)
            idx = str2double(tokIncI{2}) + 1;
            if idx >= 1 && idx <= numel(S.intReg)
                if strcmp(tokIncI{1}, 'INC')
                    S.intReg(idx) = S.intReg(idx) + 1;
                else
                    S.intReg(idx) = S.intReg(idx) - 1;
                end
                updateAll();
            end
            return;
        end

        % 10. LENH NHAY: JUMP *LABEL [IF I000<val]
        tokJump = regexp(uLin, '^JUMP\s+(\*\w+)(?:\s+IF\s+I(\d+)\s*(<|<=|>|>=|==|=)\s*([-\d]+))?', 'tokens', 'once');
        if ~isempty(tokJump)
            targetLbl = strtrim(tokJump{1});
            condMet = true;
            if length(tokJump) >= 4 && ~isempty(tokJump{2})
                regIdx = str2double(tokJump{2}) + 1;
                opStr  = tokJump{3};
                cmpVal = str2double(tokJump{4});
                regVal = S.intReg(min(max(regIdx,1), numel(S.intReg)));
                switch opStr
                    case '<',  condMet = (regVal <  cmpVal);
                    case '<=', condMet = (regVal <= cmpVal);
                    case '>',  condMet = (regVal >  cmpVal);
                    case '>=', condMet = (regVal >= cmpVal);
                    case {'==', '='}, condMet = (regVal == cmpVal);
                end
            end
            if condMet && isKey(labelMap, targetLbl)
                nextPc = labelMap(targetLbl);
            end
            return;
        end

        % 11. LENH DICH CHUYEN TUONG DOI: IMOV P00x hoac IMOV X=.. Y=.. Z=..
        if startsWith(uLin, 'IMOV')
            rIdx = S.activeRobot;
            qCurRad = deg2rad(S.qDeg(rIdx, :));
            [~, T_tcp] = forwardKinematicsMotoMINI(qCurRad, getRobotBaseTform(rIdx));
            dXYZ = [0; 0; 0];

            tokP = regexp(uLin, '\<(P\d+)\>', 'tokens', 'once');
            if ~isempty(tokP) && isKey(S.posVarsP, tokP{1})
                pVal = S.posVarsP(tokP{1});
                dXYZ = [pVal(1); pVal(2); pVal(3)] / 1000.0;
            else
                dx = parseNumParam(uLin, 'X', 0) / 1000.0;
                dy = parseNumParam(uLin, 'Y', 0) / 1000.0;
                dz = parseNumParam(uLin, 'Z', 0) / 1000.0;
                dXYZ = [dx; dy; dz];
            end

            T_goal = T_tcp;
            if contains(uLin, 'TF') % Tool Frame incremental
                T_goal(1:3, 4) = T_tcp(1:3, 4) + T_tcp(1:3, 1:3) * dXYZ;
            elseif strcmp(activeFrame, 'USER1') || contains(uLin, 'UF#')
                T_goal(1:3, 4) = T_tcp(1:3, 4) + S.T_world_user1(1:3, 1:3) * dXYZ;
            else
                T_goal(1:3, 4) = T_tcp(1:3, 4) + dXYZ;
            end

            [qGoalRad, ok] = solveIKMotoMINI(T_goal, qCurRad, getRobotBaseTform(rIdx), S.jointLimitsDeg);
            if ok
                animateRobotMotion(rIdx, S.qDeg(rIdx, :), rad2deg(qGoalRad), 'MOVL', 12);
            else
                setStatus(['[INFORM IK WARN] Khong the IMOV tai dong: ', lin], 'warn');
            end
            return;
        end

        % 12. LENH CHUYEN DONG CHINH: MOVJ / MOVL
        if startsWith(uLin, 'MOVJ') || startsWith(uLin, 'MOVL')
            motionType = uLin(1:4);
            rIdx = S.activeRobot;
            qTargetDeg = [];

            % Truong hop 1: Tham chieu bien khop C000xx
            tokC = regexp(uLin, '\<(C\d+)\>', 'tokens', 'once');
            if ~isempty(tokC) && isKey(S.posVarsC, tokC{1})
                qTargetDeg = S.posVarsC(tokC{1});
            end

            % Truong hop 2: Tham chieu bien De-cac P00x
            tokP = regexp(uLin, '\<(P\d+)\>', 'tokens', 'once');
            if isempty(qTargetDeg) && ~isempty(tokP) && isKey(S.posVarsP, tokP{1})
                vals = S.posVarsP(tokP{1});
                useUserFrame = strcmp(activeFrame, 'USER1') || contains(uLin, 'UF#(1)');
                qTargetDeg = resolveCartesianTargetToJoints(rIdx, vals, useUserFrame);
            end

            % Truong hop 3: Toa do truc tiep X=.. Y=.. Z=.. tren dong lenh
            if isempty(qTargetDeg) && (contains(uLin, 'X=') || contains(uLin, 'Y=') || contains(uLin, 'Z='))
                [~, T_cur] = forwardKinematicsMotoMINI(deg2rad(S.qDeg(rIdx,:)), getRobotBaseTform(rIdx));
                curMM = T_cur(1:3, 4) * 1000;
                xVal = parseNumParam(uLin, 'X', curMM(1));
                yVal = parseNumParam(uLin, 'Y', curMM(2));
                zVal = parseNumParam(uLin, 'Z', curMM(3));
                rxVal = parseNumParam(uLin, 'RX', 180);
                ryVal = parseNumParam(uLin, 'RY', 0);
                rzVal = parseNumParam(uLin, 'RZ', 0);
                useUserFrame = strcmp(activeFrame, 'USER1') || contains(uLin, 'UF#(1)');
                qTargetDeg = resolveCartesianTargetToJoints(rIdx, [xVal, yVal, zVal, rxVal, ryVal, rzVal], useUserFrame);
            end

            % Truong hop 4: Goc khop truc tiep J1=.. J2=.. tren dong lenh
            if isempty(qTargetDeg) && (contains(uLin, 'J1=') || contains(uLin, 'S='))
                qCur = S.qDeg(rIdx, :);
                qTargetDeg = [
                    parseNumParam(uLin, 'J1', parseNumParam(uLin, 'S', qCur(1))), ...
                    parseNumParam(uLin, 'J2', parseNumParam(uLin, 'L', qCur(2))), ...
                    parseNumParam(uLin, 'J3', parseNumParam(uLin, 'U', qCur(3))), ...
                    parseNumParam(uLin, 'J4', parseNumParam(uLin, 'R', qCur(4))), ...
                    parseNumParam(uLin, 'J5', parseNumParam(uLin, 'B', qCur(5))), ...
                    parseNumParam(uLin, 'J6', parseNumParam(uLin, 'T', qCur(6)))
                ];
            end

            if ~isempty(qTargetDeg)
                animateRobotMotion(rIdx, S.qDeg(rIdx, :), qTargetDeg, motionType, 14);
            else
                setStatus(['[INFORM SYNTAX] Khong tim thay toa do dich cho: ', lin], 'warn');
            end
            return;
        end
    end

    function executeInformDOUT(otNum, isOn)
        switch otNum
            case 1 % OT#(1): Giac hut chan khong Robot 1
                S.gripOn(1) = isOn;
                handleGripperLogic(1);
                updateAll();
            case 2 % OT#(2): Giac hut chan khong Robot 2
                S.gripOn(2) = isOn;
                handleGripperLogic(2);
                updateAll();
            case 3 % OT#(3): Bang tai 1 chay dua phoi den tram R1
                S.convRun(1) = isOn;
                if isOn && strcmp(S.sampleState, 'conv1')
                    yStart = S.samplePos(2);
                    yGoal  = -0.10;
                    for y = linspace(yStart, yGoal, 15)
                        if ~isvalid(fig) || S.eStop || ~S.servoOn, return; end
                        S.samplePos(2) = y;
                        updateAll();
                        pause(0.025);
                    end
                end
            case 4 % OT#(4): Bang tai 2 chay dua phoi den vi tri phan loai R2
                S.convRun(2) = isOn;
                if isOn && strcmp(S.sampleState, 'conv2')
                    xStart = S.samplePos(1);
                    xGoal  = 0.64;
                    for x = linspace(xStart, xGoal, 15)
                        if ~isvalid(fig) || S.eStop || ~S.servoOn, return; end
                        S.samplePos(1) = x;
                        updateAll();
                        pause(0.025);
                    end
                end
        end
    end

    function qDegSol = resolveCartesianTargetToJoints(rIdx, xyzRpy, useUserFrame)
        pLocal = [xyzRpy(1); xyzRpy(2); xyzRpy(3)] / 1000.0;
        R_local = rpy2rotm_local(deg2rad(xyzRpy(4)), deg2rad(xyzRpy(5)), deg2rad(xyzRpy(6)));
        T_local = eye(4);
        T_local(1:3, 1:3) = R_local;
        T_local(1:3, 4) = pLocal;

        if useUserFrame
            T_goal = S.T_world_user1 * T_local;
        else
            T_goal = T_local;
        end

        [qSolRad, ok] = solveIKMotoMINI(T_goal, deg2rad(S.qDeg(rIdx, :)), getRobotBaseTform(rIdx), S.jointLimitsDeg);
        if ~ok
            % Fallback: giu dau hut thang dung (Roll=180, Pitch=0)
            T_goal(1:3, 1:3) = rotx_3x3(pi);
            [qSolRad, ok] = solveIKMotoMINI(T_goal, deg2rad(S.qDeg(rIdx, :)), getRobotBaseTform(rIdx), S.jointLimitsDeg);
        end
        if ok
            qDegSol = rad2deg(qSolRad);
        else
            qDegSol = [];
        end
    end

    % =====================================================================
    % HAM NOI SUY CHUYEN DONG (MOVJ & MOVL) VA BAN XOAY
    % =====================================================================
    function animateRobotMotion(rIdx, qStartDeg, qGoalDeg, motionType, nSteps)
        T_base = getRobotBaseTform(rIdx);
        qStartRad = deg2rad(qStartDeg);
        qGoalRad  = deg2rad(qGoalDeg);

        [~, T0] = forwardKinematicsMotoMINI(qStartRad, T_base);
        [~, T1] = forwardKinematicsMotoMINI(qGoalRad,  T_base);
        p0 = T0(1:3, 4);
        p1 = T1(1:3, 4);

        qPrevRad = qStartRad;
        for step = 1:nSteps
            if ~isvalid(fig) || S.eStop || ~S.servoOn, return; end
            s = step / nSteps;
            u = 0.5 * (1 - cos(pi * s));

            if strcmpi(motionType, 'MOVL')
                pInterp = (1 - u) * p0 + u * p1;
                T_step = T1;
                T_step(1:3, 4) = pInterp;
                [qStepRad, ok] = solveIKMotoMINI(T_step, qPrevRad, T_base, S.jointLimitsDeg);
                if ~ok
                    qStepRad = (1 - u) * qStartRad + u * qGoalRad;
                end
            else
                qStepRad = (1 - u) * qStartRad + u * qGoalRad;
            end

            qPrevRad = qStepRad;
            S.qDeg(rIdx, :) = rad2deg(qStepRad);
            updateAll();
            pause(0.018);
        end
    end

    function animateRotaryTable(angStart, angGoal, nSteps)
        pCenter = [0.22, 0.26];
        relVec = S.samplePos(1:2) - pCenter;
        for step = 1:nSteps
            if ~isvalid(fig) || S.eStop || ~S.servoOn, return; end
            u = step / nSteps;
            angNow = (1 - u) * angStart + u * angGoal;
            dAng = deg2rad(angNow - angStart);
            S.rotaryAngleDeg = angNow;

            if strcmp(S.sampleState, 'rotary')
                R2d = [cos(dAng), -sin(dAng); sin(dAng), cos(dAng)];
                newXY = pCenter + (R2d * relVec')';
                S.samplePos(1:2) = newXY;
            end
            updateAll();
            pause(0.022);
        end
    end

    function pSlot = getRackSlotPos(slotIdx)
        idx = max(1, min(slotIdx, 6));
        row = floor((idx-1)/3);
        col = mod(idx-1, 3);
        x = 0.735 + col * 0.045;
        y = -0.045 + row * 0.050;
        pSlot = [x, y, 0.022];
    end

    function T_base = getRobotBaseTform(rIdx)
        if rIdx == 1
            T_base = S.T_world_r1;
        else
            T_base = S.T_world_r2;
        end
    end

    % =====================================================================
    % CAP NHAT TOAN BO CANH 3D VA GIAO DIEN TEACH PENDANT
    % =====================================================================
    function updateAll()
        if ~isvalid(fig), return; end

        % 1. Tinh Forward Kinematics cho Robot 1 va Robot 2
        [T_links_R1, T_tcp_R1] = forwardKinematicsMotoMINI(deg2rad(S.qDeg(1, :)), S.T_world_r1);
        [T_links_R2, T_tcp_R2] = forwardKinematicsMotoMINI(deg2rad(S.qDeg(2, :)), S.T_world_r2);

        for k = 1:7
            set(G.hLinkR1(k), 'Matrix', T_links_R1{k});
            set(G.hLinkR2(k), 'Matrix', T_links_R2{k});
        end
        set(G.hTcpFrameR1, 'Matrix', T_tcp_R1);
        set(G.hTcpFrameR2, 'Matrix', T_tcp_R2);

        % 2. Cap nhat Ban xoay Truc A
        T_rot = trvec2tform_local([0.22, 0.26, -0.025]) * rotz_tform(deg2rad(S.rotaryAngleDeg));
        set(G.hRotary, 'Matrix', T_rot);

        % 3. Cap nhat vi tri Phoi mau / Ong nghiem
        if strcmp(S.sampleState, 'r1_grip')
            pSample = (T_tcp_R1 * [0; 0; 0.015; 1])';
            S.samplePos = pSample(1:3);
        elseif strcmp(S.sampleState, 'r2_grip')
            pSample = (T_tcp_R2 * [0; 0; 0.015; 1])';
            S.samplePos = pSample(1:3);
        end
        set(G.hSample, 'Matrix', trvec2tform_local(S.samplePos));

        for m = 1:6
            if m <= S.rackCount
                set(G.hRackSamples(m), 'Visible', 'on');
            else
                set(G.hRackSamples(m), 'Visible', 'off');
            end
        end

        % 4. Cap nhat Vet quy dao TCP (3D Trajectory Trail)
        p1 = T_tcp_R1(1:3, 4)';
        p2 = T_tcp_R2(1:3, 4)';
        if isempty(S.trailR1) || norm(p1 - S.trailR1(end, :)) > 0.002
            S.trailR1 = [S.trailR1; p1];
            if size(S.trailR1, 1) > 250, S.trailR1(1, :) = []; end
        end
        if isempty(S.trailR2) || norm(p2 - S.trailR2(end, :)) > 0.002
            S.trailR2 = [S.trailR2; p2];
            if size(S.trailR2, 1) > 250, S.trailR2(1, :) = []; end
        end
        set(G.hTrailR1, 'XData', S.trailR1(:,1), 'YData', S.trailR1(:,2), 'ZData', S.trailR1(:,3));
        set(G.hTrailR2, 'XData', S.trailR2(:,1), 'YData', S.trailR2(:,2), 'ZData', S.trailR2(:,3));

        % 5. Cap nhat Den thap Tin hieu (Signal Tower Light)
        if S.eStop
            set(G.hLightRed,   'FaceColor', [1.0 0.1 0.1]);
            set(G.hLightYel,   'FaceColor', [0.3 0.25 0.05]);
            set(G.hLightGreen, 'FaceColor', [0.05 0.25 0.08]);
        elseif ~S.servoOn
            set(G.hLightRed,   'FaceColor', [0.3 0.08 0.08]);
            set(G.hLightYel,   'FaceColor', [1.0 0.85 0.1]);
            set(G.hLightGreen, 'FaceColor', [0.05 0.25 0.08]);
        else
            set(G.hLightRed,   'FaceColor', [0.3 0.08 0.08]);
            set(G.hLightYel,   'FaceColor', [0.3 0.25 0.05]);
            set(G.hLightGreen, 'FaceColor', [0.1 0.95 0.3]);
        end

        visGlass = 'off'; if S.showSafetyGlass, visGlass = 'on'; end
        visFrame = 'off'; if S.showFrames, visFrame = 'on'; end
        set(G.hSafetyGlass, 'Visible', visGlass);
        set(G.hFramesGroup, 'Visible', visFrame);

        % 6. Cap nhat Sliders, EditBoxes va Man hinh LCD DRO
        rIdx = S.activeRobot;
        qCur = S.qDeg(rIdx, :);
        for j = 1:6
            UI.sldJoint(j).Value = qCur(j);
            UI.edtJoint(j).String = sprintf('%.1f', qCur(j));
        end
        UI.sldRotary.Value = S.rotaryAngleDeg;
        UI.edtRotary.String = sprintf('%.1f', S.rotaryAngleDeg);

        if S.gripOn(rIdx)
            UI.btnGrip.String = sprintf('OT#%d HUT: ON', rIdx);
            UI.btnGrip.BackgroundColor = [0.15 0.72 0.35];
        else
            UI.btnGrip.String = sprintf('OT#%d HUT: OFF', rIdx);
            UI.btnGrip.BackgroundColor = [0.35 0.35 0.40];
        end

        if rIdx == 1, T_tcp = T_tcp_R1; else, T_tcp = T_tcp_R2; end
        if strcmp(S.coordMode, 'USER1')
            T_disp = inv_tform(S.T_world_user1) * T_tcp;
            frameTag = 'R1 USER#1';
        else
            T_disp = T_tcp;
            frameTag = sprintf('R%d WORLD ', rIdx);
        end
        posMM = T_disp(1:3, 4) * 1000;
        rpyDeg = rad2deg(rotm2rpy_local(T_disp(1:3, 1:3)));

        UI.lblJointDRO.String = sprintf( ...
            'R%d JOINT: S:%6.1f° | L:%6.1f° | U:%6.1f° | R:%6.1f° | B:%6.1f° | T:%6.1f°', ...
            rIdx, qCur(1), qCur(2), qCur(3), qCur(4), qCur(5), qCur(6));

        UI.lblCartDRO.String = sprintf( ...
            '%s: X:%6.1f Y:%6.1f Z:%6.1f mm | Rx:%6.1f° Ry:%5.1f° Rz:%6.1f°', ...
            frameTag, posMM(1), posMM(2), posMM(3), rpyDeg(1), rpyDeg(2), rpyDeg(3));

        sVac1 = 'OFF'; if S.gripOn(1), sVac1 = 'ON '; end
        sVac2 = 'OFF'; if S.gripOn(2), sVac2 = 'ON '; end
        UI.lblLabDRO.String = sprintf( ...
            'EXTA:%6.1f° | OT#1(R1):%s | OT#2(R2):%s | I000:%2d | KHAY LAB: %d/6', ...
            S.rotaryAngleDeg, sVac1, sVac2, S.intReg(1), S.rackCount);

        drawnow limitrate;
    end
end

%% ========================================================================
% CHUONG TRINH YASKAWA INFORM III (.JBI) MAU CHO PHONG THI NGHIEM
% ========================================================================
function lines = getDefaultInformProgram()
    lines = {
        '/JOB'
        '//NAME LAB_WORKCELL_AUTO'
        '//POS'
        ''' --- Khai bao bien Khop C000xx (S,L,U,R,B,T deg) & De-cac P00x (X,Y,Z,Rx,Ry,Rz) ---'
        'C00000=0.0,15.0,25.0,0.0,-10.0,0.0'
        'P000=220.0,-100.0,95.0,180.0,0.0,0.0'
        'P001=220.0,-100.0,22.0,180.0,0.0,0.0'
        'P002=220.0,190.0,95.0,180.0,0.0,0.0'
        'P003=220.0,190.0,22.0,180.0,0.0,0.0'
        'P004=290.0,260.0,95.0,180.0,0.0,0.0'
        'P005=290.0,260.0,22.0,180.0,0.0,0.0'
        'P006=420.0,260.0,90.0,180.0,0.0,0.0'
        'P007=420.0,260.0,22.0,180.0,0.0,0.0'
        'P008=640.0,260.0,90.0,180.0,0.0,0.0'
        'P009=640.0,260.0,22.0,180.0,0.0,0.0'
        'P010=780.0,-20.0,95.0,180.0,0.0,0.0'
        'P011=780.0,-20.0,22.0,180.0,0.0,0.0'
        '//INST'
        '///DATE 2026/11/09 06:00'
        '///COMM Yaskawa MotoMINI Lab Automation INFORM III'
        'NOP'
        ''' 1. Cap phoi mau moi & dua 2 Robot ve Home'
        'PULSE OT#(5)'
        'EXTA=0.0'
        'SETROBOT 1'
        'MOVJ C00000 VJ=50.00'
        'SETROBOT 2'
        'MOVJ C00000 VJ=50.00'
        ''' 2. Chay Bang tai 1 (OT#3) dua mau toi tram Robot 1'
        'DOUT OT#(3) ON'
        'TIMER T=0.15'
        'DOUT OT#(3) OFF'
        ''' 3. Robot 1 gap mau tu Bang tai 1 dat len Dia xoay Truc A'
        'SETROBOT 1'
        'MOVJ P000 VJ=60.00'
        'MOVL P001 V=150.0'
        'DOUT OT#(1) ON'
        'TIMER T=0.15'
        'IMOV X=0.0 Y=0.0 Z=75.0 V=200.0'
        'MOVJ P002 VJ=60.00'
        'MOVL P003 V=150.0'
        'DOUT OT#(1) OFF'
        'MOVL P002 V=200.0'
        'MOVJ C00000 VJ=50.00'
        ''' 4. Quay Dia xoay Truc A (EXTA) +90 do sang tram Robot 2'
        'EXTA=90.0'
        'TIMER T=0.15'
        ''' 5. Robot 2 gap mau tu Dia xoay dat len Bang tai 2'
        'SETROBOT 2'
        'MOVJ P004 VJ=60.00'
        'MOVL P005 V=150.0'
        'DOUT OT#(2) ON'
        'TIMER T=0.15'
        'MOVL P004 V=200.0'
        'MOVJ P006 VJ=60.00'
        'MOVL P007 V=150.0'
        'DOUT OT#(2) OFF'
        'MOVL P006 V=200.0'
        ''' 6. Chay Bang tai 2 (OT#4) dua mau toi tram phan loai'
        'DOUT OT#(4) ON'
        'TIMER T=0.15'
        'DOUT OT#(4) OFF'
        ''' 7. Robot 2 gap mau xep vao Khay Xet Nghiem (Lab Sample Rack)'
        'MOVJ P008 VJ=60.00'
        'MOVL P009 V=150.0'
        'DOUT OT#(2) ON'
        'TIMER T=0.15'
        'MOVL P008 V=200.0'
        'MOVJ P010 VJ=60.00'
        'MOVL P011 V=150.0'
        'DOUT OT#(2) OFF'
        'MOVL P010 V=200.0'
        'MOVJ C00000 VJ=50.00'
        'INC I000'
        'END'
    };
end

function val = parseNumParam(str, keyName, defaultVal)
    pat = ['\<', keyName, '\s*=\s*([-\d\.]+)'];
    tok = regexp(str, pat, 'tokens', 'once', 'ignorecase');
    if ~isempty(tok)
        val = str2double(tok{1});
        if isnan(val), val = defaultVal; end
    else
        val = defaultVal;
    end
end

function writeLinesToFile(filePath, linesCell)
    fid = fopen(filePath, 'w', 'n', 'UTF-8');
    if fid == -1, return; end
    for i = 1:length(linesCell)
        fprintf(fid, '%s\n', linesCell{i});
    end
    fclose(fid);
end

%% ========================================================================
% DONG HOC THUAN (FORWARD KINEMATICS) CHUAN THEO URDF MOTOMINI
% ========================================================================
function [T_links, T_tcp] = forwardKinematicsMotoMINI(qRad, T_world_base)
    T0 = T_world_base;
    T1 = T0 * trvec2tform_local([0, 0, 0.103]) * rotz_tform(qRad(1));
    T2 = T1 * trvec2tform_local([0.020, 0, 0]) * roty_tform(qRad(2));
    T3 = T2 * trvec2tform_local([0, 0, 0.165]) * roty_tform(-qRad(3));
    T4 = T3 * trvec2tform_local([0.165, 0, 0]) * rotx_tform(-qRad(4));
    T5 = T4 * roty_tform(-qRad(5));
    T6 = T5 * rotz_tform(qRad(6));

    T_links = {T0, T1, T2, T3, T4, T5, T6};

    T_tool0 = T6 * trvec2tform_local([0, 0, -0.040]) * rotx_tform(pi);
    T_tcp   = T_tool0 * trvec2tform_local([0, 0, 0.050]);
end

%% ========================================================================
% DONG HOC NGHICH (INVERSE KINEMATICS) 6-DOF KET HOP GIAI TICH + JACOBIAN DLS
% ========================================================================
function [qSolRad, isSuccess] = solveIKMotoMINI(T_target_world, qSeedRad, T_world_base, jointLimitsDeg)
    limRad = deg2rad(jointLimitsDeg);
    T_base_target = inv_tform(T_world_base) * T_target_world;

    p_tcp = T_base_target(1:3, 4);
    R_tcp = T_base_target(1:3, 1:3);
    p_wrist = p_tcp - R_tcp(:, 3) * 0.090;

    qInit = qSeedRad(:)';
    q1 = atan2(p_wrist(2), p_wrist(1));
    r_horiz = hypot(p_wrist(1), p_wrist(2)) - 0.020;
    z_vert  = p_wrist(3) - 0.103;

    L2 = 0.165;
    L3 = 0.165;
    d2 = r_horiz^2 + z_vert^2;
    cosBeta = (d2 - L2^2 - L3^2) / (2 * L2 * L3);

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

    candidates = {qInit, qSeedRad(:)'};
    qSolRad = qSeedRad(:)';
    isSuccess = false;

    for c = 1:length(candidates)
        q = candidates{c};
        lambda = 0.015;
        for iter = 1:65
            [~, T_cur] = forwardKinematicsMotoMINI(q, T_world_base);
            errPos = T_target_world(1:3, 4) - T_cur(1:3, 4);
            R_err  = T_target_world(1:3, 1:3) * T_cur(1:3, 1:3)';
            errRot = rotm2axangVec_local(R_err);
            errVec = [errPos; errRot];

            if norm(errPos) < 5e-4 && norm(errRot) < 5e-3
                qSolRad = clampJoints(q, limRad);
                isSuccess = true;
                return;
            end

            J = numericJacobianMotoMINI(q, T_world_base, T_cur);
            dq = (J' * J + (lambda^2) * eye(6)) \ (J' * errVec);
            if norm(dq) > 0.35
                dq = dq * (0.35 / norm(dq));
            end
            q = clampJoints(q + dq', limRad);
        end

        [~, T_cur] = forwardKinematicsMotoMINI(q, T_world_base);
        if norm(T_target_world(1:3, 4) - T_cur(1:3, 4)) < 2.5e-3
            qSolRad = clampJoints(q, limRad);
            isSuccess = true;
            return;
        end
    end
end

function J = numericJacobianMotoMINI(q, T_world_base, T_cur)
    J = zeros(6, 6);
    epsVal = 1e-6;
    for i = 1:6
        qPert = q;
        qPert(i) = qPert(i) + epsVal;
        [~, T_p] = forwardKinematicsMotoMINI(qPert, T_world_base);
        J(1:3, i) = (T_p(1:3, 4) - T_cur(1:3, 4)) / epsVal;
        R_d = T_p(1:3, 1:3) * T_cur(1:3, 1:3)';
        J(4:6, i) = rotm2axangVec_local(R_d) / epsVal;
    end
end

function qClamped = clampJoints(q, limRad)
    qClamped = q;
    for i = 1:6
        qClamped(i) = min(max(q(i), limRad(i, 1)), limRad(i, 2));
    end
end

%% ========================================================================
% XAY DUNG KHONG GIAN 3D PHONG THI NGHIEM VA NAP MESH STL MOTOMINI
% ========================================================================
function G = build3DLabScene(ax, meshDir, S)
    % 1. Ban thi nghiem cong nghiep (Lab Workbench)
    drawBox(ax, [1.40, 1.10, 0.04], [0.42, -0.02, -0.08], 0, [0.82 0.85 0.88], 1.0);
    drawBox(ax, [1.34, 1.04, 0.004], [0.42, -0.02, -0.059], 0, [0.18 0.36 0.42], 1.0);

    legCoords = [-0.22, -0.50; 1.06, -0.50; -0.22, 0.46; 1.06, 0.46];
    for k = 1:4
        drawBox(ax, [0.06, 0.06, 0.42], [legCoords(k,1), legCoords(k,2), -0.31], 0, [0.25 0.27 0.32], 1.0);
    end

    % Be do Robot 1 va Robot 2
    drawCylinder(ax, 0.085, 0.06, [0.0, 0.0, -0.03], [0.22 0.25 0.30], 1.0);
    drawCylinder(ax, 0.085, 0.06, [0.58, 0.14, -0.03], [0.22 0.25 0.30], 1.0);

    % 2. Hai Bang tai vuong goc chu L (theo dung moto.urdf)
    drawBox(ax, [0.14, 0.56, 0.06], [0.22, -0.14, -0.03], 0, [0.10 0.52 0.32], 1.0);
    drawBox(ax, [0.11, 0.54, 0.004], [0.22, -0.14, 0.001], 0, [0.18 0.22 0.20], 1.0);

    drawBox(ax, [0.14, 0.60, 0.06], [0.64, 0.26, -0.03], -pi/2, [0.08 0.45 0.55], 1.0);
    drawBox(ax, [0.11, 0.58, 0.004], [0.64, 0.26, 0.001], -pi/2, [0.18 0.22 0.24], 1.0);

    % 3. Dia xoay trung gian Truc A (Rotary Table A)
    G.hRotary = hgtransform('Parent', ax);
    drawCylinder(G.hRotary, 0.085, 0.05, [0, 0, 0], [0.82 0.84 0.88], 1.0);
    drawBox(G.hRotary, [0.15, 0.012, 0.004], [0, 0, 0.026], 0, [0.90 0.35 0.10], 1.0);
    drawBox(G.hRotary, [0.012, 0.15, 0.004], [0, 0, 0.026], 0, [0.15 0.45 0.85], 1.0);

    % 4. Thiet bi Phong Thi Nghiem:
    % a) Khay dung mau xet nghiem 6 vi tri (Lab Sample Rack)
    drawBox(ax, [0.16, 0.12, 0.035], [0.78, -0.02, -0.042], 0, [0.18 0.48 0.82], 1.0);
    G.hRackSamples = gobjects(1, 6);
    for idx = 1:6
        r = floor((idx-1)/3);
        c = mod(idx-1, 3);
        sx = 0.735 + c * 0.045;
        sy = -0.045 + r * 0.050;
        drawCylinder(ax, 0.014, 0.010, [sx, sy, -0.022], [0.10 0.22 0.40], 1.0);
        G.hRackSamples(idx) = drawCylinder(ax, 0.012, 0.042, [sx, sy, 0.005], [0.95 0.28 0.32], 1.0);
        set(G.hRackSamples(idx), 'Visible', 'off');
    end

    % b) May phan tich mau tu dong (Bio-Lab Analyzer Machine)
    drawBox(ax, [0.20, 0.26, 0.26], [0.99, 0.26, 0.07], 0, [0.90 0.92 0.95], 1.0);
    drawBox(ax, [0.02, 0.16, 0.12], [0.888, 0.26, 0.02], 0, [0.15 0.20 0.25], 1.0);
    drawBox(ax, [0.01, 0.14, 0.08], [0.888, 0.26, 0.13], 0, [0.10 0.65 0.85], 1.0);

    % c) Tu dieu khien Yaskawa YRC1000micro
    drawBox(ax, [0.22, 0.18, 0.24], [-0.12, -0.36, 0.06], 0, [0.12 0.28 0.68], 1.0);
    drawBox(ax, [0.01, 0.14, 0.18], [-0.008, -0.36, 0.06], 0, [0.22 0.24 0.28], 1.0);

    % d) Cot den bao trang thai 3 tang (Signal Tower Light)
    drawCylinder(ax, 0.012, 0.26, [-0.14, 0.36, 0.07], [0.75 0.75 0.78], 1.0);
    G.hLightGreen = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.22], [0.1 0.95 0.3], 1.0);
    G.hLightYel   = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.265], [0.3 0.25 0.05], 1.0);
    G.hLightRed   = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.31], [0.3 0.08 0.08], 1.0);

    % e) Khung vach kinh bao ve an toan trong suot (Safety Glass Enclosure)
    G.hSafetyGlass = hggroup('Parent', ax);
    drawBox(G.hSafetyGlass, [1.36, 0.01, 0.44], [0.42,  0.50, 0.16], 0, [0.65 0.88 0.98], 0.14);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [-0.26, -0.02, 0.16], 0, [0.65 0.88 0.98], 0.14);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [1.10, -0.02, 0.16], 0, [0.65 0.88 0.98], 0.14);

    % 5. Phoi mau / Ong nghiem di dong (Active Sample Workpiece)
    G.hSample = hgtransform('Parent', ax);
    drawCylinder(G.hSample, 0.018, 0.036, [0, 0, 0], [0.95 0.75 0.15], 1.0);
    drawCylinder(G.hSample, 0.012, 0.012, [0, 0, 0.022], [0.92 0.20 0.25], 1.0);

    % 6. Nap 7 file Mesh STL cua Yaskawa MotoMINI cho Robot 1 va Robot 2
    stlFiles = {'base_link.stl', 'link_1_s.stl', 'link_2_l.stl', 'link_3_u.stl', ...
                'link_4_r.stl', 'link_5_b.stl', 'link_6_t.stl'};

    G.hLinkR1 = gobjects(1, 7);
    G.hLinkR2 = gobjects(1, 7);
    colorR1 = [33/255, 58/255, 205/255];
    colorR2 = [25/255, 110/255, 220/255];

    for k = 1:7
        G.hLinkR1(k) = hgtransform('Parent', ax);
        G.hLinkR2(k) = hgtransform('Parent', ax);
        stlPath = fullfile(meshDir, stlFiles{k});
        if isfile(stlPath)
            TR = stlread(stlPath);
            c1 = colorR1;
            c2 = colorR2;
            if k == 7
                c1 = [0.78 0.80 0.84];
                c2 = [0.78 0.80 0.84];
            end
            patch('Parent', G.hLinkR1(k), 'Faces', TR.ConnectivityList, 'Vertices', TR.Points, ...
                'FaceColor', c1, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'SpecularStrength', 0.4);
            patch('Parent', G.hLinkR2(k), 'Faces', TR.ConnectivityList, 'Vertices', TR.Points, ...
                'FaceColor', c2, 'EdgeColor', 'none', 'FaceLighting', 'gouraud', 'SpecularStrength', 0.4);
        end
    end

    drawCylinder(G.hLinkR1(7), 0.012, 0.050, [0, 0, -0.065], [0.22 0.22 0.25], 1.0);
    drawCylinder(G.hLinkR2(7), 0.012, 0.050, [0, 0, -0.065], [0.90 0.42 0.12], 1.0);

    % 7. Cac He truc Toa do (WORLD, USER#1, TCP R1, TCP R2) va Nhan 3D
    G.hFramesGroup = hggroup('Parent', ax);
    drawCoordFrame(G.hFramesGroup, eye(4), 0.09, 'WORLD');
    drawCoordFrame(G.hFramesGroup, S.T_world_user1, 0.08, 'USER#1 (30°)');

    G.hTcpFrameR1 = hgtransform('Parent', G.hFramesGroup);
    G.hTcpFrameR2 = hgtransform('Parent', G.hFramesGroup);
    drawCoordFrame(G.hTcpFrameR1, eye(4), 0.055, 'TCP1');
    drawCoordFrame(G.hTcpFrameR2, eye(4), 0.055, 'TCP2');

    text(ax, 0.0,  0.0,  0.37, 'ROBOT 1 (R1)', 'Color', [0.5 0.85 1], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, 0.58, 0.14, 0.37, 'ROBOT 2 (R2)', 'Color', [1 0.75 0.4], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, 0.22, 0.26, 0.06, 'Truc A (EXTA)', 'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.78, -0.02, 0.06, 'Khay Mau Lab', 'Color', [0.6 0.9 1], 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.99, 0.26, 0.23, 'May Phan Tich', 'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');

    G.hTrailR1 = plot3(ax, nan, nan, nan, '-', 'Color', [0.2 1.0 0.5], 'LineWidth', 1.8);
    G.hTrailR2 = plot3(ax, nan, nan, nan, '-', 'Color', [1.0 0.65 0.2], 'LineWidth', 1.8);
end

%% ========================================================================
% CAC HAM TIEN ICH HINH HOC & MA TRAN BIEN DOI DONG NHAT
% ========================================================================
function hPatch = drawBox(parent, sz, center, yawRad, colorRGB, alphaVal)
    lx = sz(1)/2; ly = sz(2)/2; lz = sz(3)/2;
    V = [-lx -ly -lz;  lx -ly -lz;  lx  ly -lz; -lx  ly -lz; ...
         -lx -ly  lz;  lx -ly  lz;  lx  ly  lz; -lx  ly  lz];
    R = [cos(yawRad) -sin(yawRad) 0; sin(yawRad) cos(yawRad) 0; 0 0 1];
    V = (R * V')' + center(:)';
    F = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
    hPatch = patch('Parent', parent, 'Vertices', V, 'Faces', F, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, ...
        'EdgeColor', [0.15 0.18 0.22], 'EdgeAlpha', alphaVal * 0.5, ...
        'FaceLighting', 'gouraud');
end

function hPatch = drawCylinder(parent, radius, height, center, colorRGB, alphaVal)
    nSides = 24;
    theta = linspace(0, 2*pi, nSides+1)';
    theta(end) = [];
    x = radius * cos(theta);
    y = radius * sin(theta);
    zBot = center(3) - height/2;
    zTop = center(3) + height/2;

    V = [[x + center(1), y + center(2), repmat(zBot, nSides, 1)]; ...
         [x + center(1), y + center(2), repmat(zTop, nSides, 1)]; ...
         [center(1), center(2), zBot]; ...
         [center(1), center(2), zTop]];

    F_side = zeros(nSides, 4);
    for i = 1:nSides
        nxt = mod(i, nSides) + 1;
        F_side(i, :) = [i, nxt, nxt + nSides, i + nSides];
    end
    hPatch = patch('Parent', parent, 'Vertices', V, 'Faces', F_side, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, 'EdgeColor', 'none', 'FaceLighting', 'gouraud');

    patch('Parent', parent, 'Vertices', V(nSides+1:2*nSides, :), 'Faces', 1:nSides, ...
        'FaceColor', colorRGB, 'FaceAlpha', alphaVal, 'EdgeColor', 'none', 'FaceLighting', 'gouraud');
end

function drawCoordFrame(parent, T, len, labelStr)
    p = T(1:3, 4);
    R = T(1:3, 1:3);
    px = p + R(:,1)*len;
    py = p + R(:,2)*len;
    pz = p + R(:,3)*len;
    line('Parent', parent, 'XData', [p(1) px(1)], 'YData', [p(2) px(2)], 'ZData', [p(3) px(3)], 'Color', [1 0.25 0.25], 'LineWidth', 2.2);
    line('Parent', parent, 'XData', [p(1) py(1)], 'YData', [p(2) py(2)], 'ZData', [p(3) py(3)], 'Color', [0.25 1 0.25], 'LineWidth', 2.2);
    line('Parent', parent, 'XData', [p(1) pz(1)], 'YData', [p(2) pz(2)], 'ZData', [p(3) pz(3)], 'Color', [0.35 0.65 1], 'LineWidth', 2.2);
    if ~isempty(labelStr)
        text('Parent', parent, 'Position', (p + R(:,3)*(len*1.15))', 'String', labelStr, ...
            'Color', [1 0.95 0.55], 'FontSize', 7.5, 'FontWeight', 'bold');
    end
end

function T = trvec2tform_local(xyz)
    T = eye(4);
    T(1:3, 4) = xyz(:);
end

function T = rotx_tform(a)
    T = eye(4);
    T(1:3, 1:3) = rotx_3x3(a);
end

function T = roty_tform(a)
    T = eye(4);
    c = cos(a); s = sin(a);
    T(1:3, 1:3) = [c 0 s; 0 1 0; -s 0 c];
end

function T = rotz_tform(a)
    T = eye(4);
    c = cos(a); s = sin(a);
    T(1:3, 1:3) = [c -s 0; s c 0; 0 0 1];
end

function R = rotx_3x3(a)
    c = cos(a); s = sin(a);
    R = [1 0 0; 0 c -s; 0 s c];
end

function T_inv = inv_tform(T)
    R = T(1:3, 1:3);
    p = T(1:3, 4);
    T_inv = eye(4);
    T_inv(1:3, 1:3) = R';
    T_inv(1:3, 4) = -R' * p;
end

function R = rpy2rotm_local(r, p, y)
    cz = cos(y); sz = sin(y);
    cy = cos(p); sy = sin(p);
    cx = cos(r); sx = sin(r);
    R = [cz*cy, cz*sy*sx - sz*cx, cz*sy*cx + sz*sx;
         sz*cy, sz*sy*sx + cz*cx, sz*sy*cx - cz*sx;
         -sy,   cy*sx,            cy*cx];
end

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

function w = rotm2axangVec_local(R)
    cosTheta = min(max((trace(R) - 1) / 2, -1), 1);
    theta = acos(cosTheta);
    if theta < 1e-6
        w = [0; 0; 0];
    else
        w = (theta / (2 * sin(theta))) * [R(3,2) - R(2,3); R(1,3) - R(3,1); R(2,1) - R(1,2)];
    end
end
