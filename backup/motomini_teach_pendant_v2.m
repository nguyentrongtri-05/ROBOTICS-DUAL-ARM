function varargout = motomini_teach_pendant()
% =========================================================================
% MOTOMINI_TEACH_PENDANT - Mo hinh Phong Thi Nghiem Nho & Teach Pendant 3D
% Mo phong Teach Pendant YASKAWA YRC1000micro + ngon ngu INFORM III (.JBI)
%
% Tham khao truc tiep tu cac file URDF/Xacro trong thu muc btl/:
%   urdf/motomini_macro.xacro, urdf/motomini_workcell.xacro, urdf/moto.urdf,
%   meshes/motomini/visual/*.stl
%
% CAC TINH NANG CHINH (v2):
%  1. He thong & an toan:
%     - Khoa che do TEACH / PLAY (giong cong tac khoa tren Pendant that):
%       TEACH: jog, day diem, sua job, FWD/BWD | PLAY: START, HOLD, chay tu dong.
%     - E-STOP, SERVO ON/OFF, he thong ALARM (ma loi + RESET), lich su ALARM/LOG.
%     - Cua an toan (IN#7): mo cua khi PLAY -> dung khan + alarm.
%     - Phat hien va cham R1-R2 & Vung giao thoa (Cube Interference) quanh Truc A.
%     - Toc do tay INCH/LOW/MED/HIGH, Override toc do PLAY 10..100%.
%  2. Jog: JOINT / WORLD / TOOL / USER#1, nut -/+ tung khop, Jog De-cac 6 truc,
%     Jog bang ban phim (giu phim 1..6 = +, Q..Y = -, 7/U = EXTA, ESC = HOLD).
%     Xoay/zoom camera bang chuot (keo = xoay, lan = zoom, double-click = ISO).
%  3. Job Editor INFORM III dang danh sach dong 0000 NOP ... END co con tro:
%     - Day diem +MOVJ/+MOVL/+MOVC/+P (tu dong SETROBOT, VJ/V/PL tuy chon).
%     - MODIFY POS (ghi de diem cua dong con tro), CHEN/SUA/XOA/LEN/XUONG, UNDO.
%     - Che do TEXT (sua ca file .JBI), kiem tra cu phap (CHECK), NEW/LOAD/SAVE.
%     - Chay tu con tro: STEP / 1 CYCLE / AUTO (lien tuc), FWD / BWD tung lenh,
%       to sang dong dang chay, dem chu ky & thoi gian chu ky.
%     - Hien thi duong day diem (path preview) cua Job trong khong gian 3D.
%  4. Tap lenh INFORM III mo phong:
%     NOP, END, RET, *LABEL, ' comment, MOVJ, MOVL, MOVC, IMOV (C/P/X=/J1=,
%     VJ=, V=, PL=, UNTIL IN#(n)=ON), SETROBOT n, UF#(0)/UF#(1), EXTA=,
%     DOUT/PULSE OT#(n), WAIT IN#(n)=ON T=, DIN Bxxx IN#(n), TIMER T=,
%     SET/ADD/SUB/MUL/DIV/INC/DEC (I/B/R), JUMP *L IF ..., CALL JOB:TEN IF ...,
%     PAUSE IF ..., MSG "...", SFTON Pxxx / SFTOFF (dich song song).
%  5. I/O: 8 dau ra OT# (bam de bat/tat), 8 dau vao IN# tu cam bien mo phong
%     (bam de FORCE), bien thanh ghi I/B/R, bien vi tri C/P (GO TO / MODIFY).
%  6. SETUP: TOOL#0 (TCP), USER#1 (so hoc hoac day 3 diem ORG/XX/XY), HOME.
% =========================================================================

    clc; close all;

    %% 1. DUONG DAN THU MUC BTL & MESH STL
    baseDir = fileparts(mfilename('fullpath'));
    if isempty(baseDir)
        baseDir = pwd;
    end
    meshDir = fullfile(baseDir, 'meshes', 'motomini', 'visual');
    jbiFileDefault = fullfile(baseDir, 'LAB_WORKCELL_AUTO.JBI');

    %% 2. TRANG THAI HE THONG (xem createInitialState o cuoi file)
    S = createInitialState(baseDir, jbiFileDefault);
    UI = struct();
    G = struct();
    fig = [];
    ax = [];
    worldTimer = [];

    %% 3. GIAO DIEN TEACH PENDANT + KHONG GIAN 3D
    buildUI();

    %% 4. MO HINH 3D PHONG THI NGHIEM VA 2 ROBOT TU STL MESHES
    G = build3DLabScene(ax, meshDir, S);

    if ~isfile(jbiFileDefault)
        writeLinesToFile(jbiFileDefault, getDefaultInformProgram());
    end

    refreshJobList();
    updateCoordButtons();
    updateModeButtons();
    updateAll();
    logEvent('He thong khoi dong - Che do TEACH, SERVO ON.');

    % Bo dinh thoi mo phong the gioi vat ly (bang tai chay nen)
    worldTimer = timer('Name', 'MotoMINI_WorldTimer', 'Period', 0.05, ...
        'ExecutionMode', 'fixedSpacing', 'BusyMode', 'drop', ...
        'TimerFcn', @onWorldTick);
    start(worldTimer);

    % API phuc vu kiem thu tu dong (khong anh huong khi dung giao dien)
    if nargout > 0
        api.fig        = fig;
        api.getState   = @getStateSnapshot;
        api.statusText = @() UI.lblStatus.String;
        api.setMode    = @onSetMode;
        api.start      = @() onStart([], []);
        api.hold       = @() onHold([], []);
        api.fwd        = @() onFwd([], []);
        api.bwd        = @() onBwd([], []);
        api.setCycle   = @(m) setCycleMode(m);
        api.setOvr     = @(p) setOverride(p);
        api.jogJoint   = @onStepJoint;
        api.jogCart    = @onCartesianJog;
        api.selectCoord = @onSelectCoord;
        api.selectRobot = @(r) onChangeRobotIdx(r);
        api.teach      = @onTeachMove;
        api.modifyPos  = @() onModifyPos([], []);
        api.setCursor  = @(i) setCursor(i);
        api.setJob     = @(lines) setJobLines(lines, true);
        api.insertLine = @(txt) insertInstrLines({txt});
        api.check      = @() onCheckJob([], []);
        api.setOutput  = @setOutput;
        api.getInput   = @getInput;
        api.forceInput = @(n, v) forceInput(n, v);
        api.resetAlarm = @() onResetAlarm([], []);
        api.goHome     = @() onGoHome([], []);
        api.close      = @() onCloseFigure([], []);
        api.setSimSpeed = @setSimSpeed;
        api.fk         = @fkR;
        api.ik         = @ikR;
        api.setJoints  = @applyJogJoints;
        api.exportCSV  = @exportCSVTo;
        api.plotData   = @() onPlotData([], []);
        api.labStart   = @(k) labStartApi(k);
        api.labGrade   = @() onLabGrade([], []);
        api.labReport  = @writeLabReport;
        varargout{1} = api;
    end

    % =====================================================================
    % CAC HAM CALLBACK & XU LY (NESTED FUNCTIONS)
    % =====================================================================

    function st = getStateSnapshot()
        st = S;
    end

    function labStartApi(k)
        UI.popLab.Value = k;
        onLabSelect(UI.popLab, []);
        onLabStart([], []);
    end

    function onCloseFigure(~, ~)
        S.running = false;
        S.holdReq = true;
        try
            if ~isempty(worldTimer) && isvalid(worldTimer)
                stop(worldTimer);
                delete(worldTimer);
            end
        catch
        end
        if ~isempty(fig) && isvalid(fig)
            delete(fig);
        end
    end

    % =====================================================================
    % XAY DUNG GIAO DIEN
    % =====================================================================
    function buildUI()
        fig = figure('Name', 'Yaskawa MotoMINI - Small Lab Workcell & INFORM III Teach Pendant (v2)', ...
            'NumberTitle', 'off', ...
            'Color', [0.10 0.12 0.16], ...
            'Units', 'normalized', ...
            'Position', [0.015 0.035 0.97 0.91], ...
            'CloseRequestFcn', @onCloseFigure, ...
            'WindowKeyPressFcn', @onKeyPress, ...
            'WindowButtonDownFcn', @onMouseDown, ...
            'WindowButtonMotionFcn', @onMouseMove, ...
            'WindowButtonUpFcn', @onMouseUp, ...
            'WindowScrollWheelFcn', @onScroll, ...
            'Interruptible', 'off', 'BusyAction', 'cancel');

        % ---------------- PANEL TRAI: KHONG GIAN 3D ----------------
        p3D = uipanel('Parent', fig, ...
            'Title', '  MO HINH 3D PHONG THI NGHIEM NHO - YASKAWA MOTOMINI WORKCELL (URDF)  ', ...
            'FontSize', 10, 'FontWeight', 'bold', ...
            'ForegroundColor', [0.40 0.85 1.00], 'BackgroundColor', [0.13 0.15 0.20], ...
            'Units', 'normalized', 'Position', [0.006 0.012 0.540 0.976]);

        ax = axes('Parent', p3D, 'Units', 'normalized', 'Position', [0.04 0.085 0.94 0.88], ...
            'Color', [0.15 0.18 0.23], ...
            'XColor', [0.85 0.85 0.85], 'YColor', [0.85 0.85 0.85], 'ZColor', [0.85 0.85 0.85], ...
            'GridColor', [0.45 0.50 0.58], 'GridAlpha', 0.35);
        hold(ax, 'on'); grid(ax, 'on'); axis(ax, 'equal');
        xlabel(ax, 'X World (m)', 'FontWeight', 'bold', 'Color', [1 0.45 0.45]);
        ylabel(ax, 'Y World (m)', 'FontWeight', 'bold', 'Color', [0.45 1 0.45]);
        zlabel(ax, 'Z World (m)', 'FontWeight', 'bold', 'Color', [0.45 0.70 1]);
        xlim(ax, [-0.32, 1.15]); ylim(ax, [-0.58, 0.54]); zlim(ax, [-0.52, 0.52]);
        view(ax, -38, 26);
        camlight(ax, 'headlight'); lighting(ax, 'gouraud');
        try
            disableDefaultInteractivity(ax);
        catch
        end
        title(ax, 'Keo chuot: xoay  |  Lan chuot: zoom  |  Double-click: ve goc ISO', ...
            'Color', [0.62 0.72 0.82], 'FontSize', 8, 'FontWeight', 'normal');

        cBtn3 = [0.22 0.28 0.38];
        mkBtn(p3D, '3D ISO',     [0.010 0.012 0.100 0.045], cBtn3, @(~,~) setView3D([-38 26]));
        mkBtn(p3D, 'TREN (XY)',  [0.115 0.012 0.100 0.045], cBtn3, @(~,~) setView3D([0 90]));
        mkBtn(p3D, 'TRUOC (XZ)', [0.220 0.012 0.100 0.045], cBtn3, @(~,~) setView3D([0 0]));
        mkBtn(p3D, 'XOA VET',    [0.325 0.012 0.100 0.045], [0.38 0.24 0.24], @onClearTrail);
        bg3 = [0.13 0.15 0.20];
        UI.chkGlass  = mkChk(p3D, 'Vach kinh',      [0.435 0.015 0.135 0.04], S.showSafetyGlass, @onToggleDisplay, bg3);
        UI.chkFrames = mkChk(p3D, 'Truc toa do',    [0.575 0.015 0.135 0.04], S.showFrames, @onToggleDisplay, bg3);
        UI.chkPath   = mkChk(p3D, 'Duong day diem', [0.715 0.015 0.150 0.04], S.showPath, @onToggleDisplay, bg3);
        UI.chkZone   = mkChk(p3D, 'Vung giao thoa', [0.865 0.015 0.130 0.04], S.showZone, @onToggleDisplay, bg3);

        % ---------------- PANEL PHAI: TEACH PENDANT ----------------
        pTP = uipanel('Parent', fig, ...
            'Title', '  YASKAWA MOTOMINI TEACH PENDANT (YRC1000micro | INFORM III)  ', ...
            'FontSize', 10, 'FontWeight', 'bold', ...
            'ForegroundColor', [1.00 0.85 0.30], 'BackgroundColor', [0.16 0.18 0.22], ...
            'Units', 'normalized', 'Position', [0.552 0.012 0.442 0.976]);

        % ===== 1. THANH HE THONG =====
        cTop = [0.19 0.22 0.27];
        pTop = uipanel('Parent', pTP, 'Title', '1. HE THONG: AN TOAN / CHE DO / ROBOT / TOA DO / TOC DO', ...
            'FontWeight', 'bold', 'ForegroundColor', [0.75 0.90 1.0], 'BackgroundColor', cTop, ...
            'Units', 'normalized', 'Position', [0.012 0.893 0.976 0.102]);

        UI.btnEStop = mkBtn(pTop, 'E-STOP',    [0.008 0.50 0.115 0.45], [0.85 0.12 0.12], @onToggleEStop, 9);
        UI.btnServo = mkBtn(pTop, 'SERVO: ON', [0.128 0.50 0.125 0.45], [0.12 0.68 0.28], @onToggleServo, 8.5);
        UI.btnTeach = mkBtn(pTop, 'TEACH',     [0.262 0.50 0.085 0.45], [0.26 0.30 0.38], @(~,~) onSetMode('TEACH'), 8.5);
        UI.btnPlay  = mkBtn(pTop, 'PLAY',      [0.349 0.50 0.075 0.45], [0.26 0.30 0.38], @(~,~) onSetMode('PLAY'), 8.5);
        UI.btnStart = mkBtn(pTop, 'START',     [0.433 0.50 0.085 0.45], [0.10 0.50 0.25], @onStart, 8.5);
        UI.btnHold  = mkBtn(pTop, 'HOLD',      [0.521 0.50 0.075 0.45], [0.75 0.42 0.10], @onHold, 8.5);
        UI.popRobot = uicontrol('Parent', pTop, 'Style', 'popupmenu', ...
            'String', {'ROBOT 1 (R1 - Trai)', 'ROBOT 2 (R2 - Phai)'}, 'Value', 1, ...
            'FontSize', 9, 'FontWeight', 'bold', ...
            'BackgroundColor', [0.12 0.32 0.65], 'ForegroundColor', 'w', ...
            'Units', 'normalized', 'Position', [0.606 0.52 0.386 0.40], 'Callback', @onChangeRobot);

        mkTxt(pTop, 'COORD:', [0.008 0.07 0.07 0.32], [1 0.85 0.3], cTop, 8, 'left');
        coordModes = {'JOINT', 'WORLD', 'TOOL', 'USER1'};
        coordLabels = {'JOINT', 'WORLD/BASE', 'TOOL (TCP)', 'USER#1'};
        UI.btnCoord = gobjects(1, 4);
        for kc = 1:4
            UI.btnCoord(kc) = mkBtn(pTop, coordLabels{kc}, [0.08 + (kc-1)*0.112, 0.05, 0.108, 0.40], ...
                [0.26 0.30 0.38], @(~,~) onSelectCoord(coordModes{kc}), 8);
        end
        mkTxt(pTop, 'SPD:', [0.530 0.07 0.05 0.32], 'w', cTop, 8, 'left');
        UI.popSpeed = uicontrol('Parent', pTop, 'Style', 'popupmenu', ...
            'String', {'INCH', 'LOW', 'MED', 'HIGH'}, 'Value', S.spdLevel, ...
            'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
            'Position', [0.580 0.05 0.160 0.40], 'Callback', @onChangeSpeed, ...
            'Tooltip', 'Toc do tay (Jog & FWD/BWD trong TEACH)');
        mkTxt(pTop, 'OVR:', [0.748 0.07 0.05 0.32], 'w', cTop, 8, 'left');
        UI.popOvr = uicontrol('Parent', pTop, 'Style', 'popupmenu', ...
            'String', {'10%', '25%', '50%', '75%', '100%'}, 'Value', 3, ...
            'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
            'Position', [0.800 0.05 0.190 0.40], 'Callback', @onChangeOvr, ...
            'Tooltip', 'Speed Override khi chay PLAY');

        % ===== 2. MAN HINH LCD =====
        cLCD = [0.06 0.11 0.09];
        pLCD = uipanel('Parent', pTP, 'Title', '2. MAN HINH GIAM SAT (LCD)', ...
            'FontWeight', 'bold', 'ForegroundColor', [0.40 1.00 0.65], 'BackgroundColor', cLCD, ...
            'Units', 'normalized', 'Position', [0.012 0.758 0.976 0.132]);
        UI.lblStatus = uicontrol('Parent', pLCD, 'Style', 'text', ...
            'String', '[READY] San sang.', 'FontName', 'Consolas', 'FontSize', 8.5, 'FontWeight', 'bold', ...
            'BackgroundColor', [0.04 0.18 0.11], 'ForegroundColor', [0.35 1.0 0.55], ...
            'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.008 0.80 0.872 0.19]);
        UI.btnReset = mkBtn(pLCD, 'RESET', [0.885 0.80 0.107 0.19], [0.50 0.22 0.22], @onResetAlarm, 7.5);
        lcdY = [0.61 0.42 0.23 0.03];
        lcdFg = {[0.80 0.95 1.0], [1.0 0.92 0.45], [0.95 0.72 0.95], [0.55 0.90 1.0]};
        lcdH = gobjects(1, 4);
        for kl = 1:4
            lcdH(kl) = uicontrol('Parent', pLCD, 'Style', 'text', 'String', '', ...
                'FontName', 'Consolas', 'FontSize', 8.2, 'FontWeight', 'bold', ...
                'BackgroundColor', cLCD, 'ForegroundColor', lcdFg{kl}, ...
                'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.008 lcdY(kl) 0.984 0.18]);
        end
        UI.lblJointDRO = lcdH(1); UI.lblCartDRO = lcdH(2); UI.lblIODRO = lcdH(3); UI.lblRunDRO = lcdH(4);

        % ===== 3. BAN PHIM JOG (luon hien thi, giong phim cung tren Pendant) =====
        buildJogPanel(pTP);

        % ===== 4. CAC TAB CHUC NANG =====
        UI.tabs = uitabgroup('Parent', pTP, 'Units', 'normalized', 'Position', [0.012 0.008 0.976 0.495]);
        cTab = [0.17 0.19 0.24];
        tJob = uitab(UI.tabs, 'Title', 'JOB INFORM', 'BackgroundColor', cTab);
        tIO  = uitab(UI.tabs, 'Title', 'I/O', 'BackgroundColor', cTab);
        tVar = uitab(UI.tabs, 'Title', 'BIEN', 'BackgroundColor', cTab);
        tSet = uitab(UI.tabs, 'Title', 'SETUP', 'BackgroundColor', cTab);
        tDat = uitab(UI.tabs, 'Title', 'DU LIEU', 'BackgroundColor', cTab);
        tLab = uitab(UI.tabs, 'Title', 'THI NGHIEM', 'BackgroundColor', cTab);
        tLog = uitab(UI.tabs, 'Title', 'ALARM / LOG', 'BackgroundColor', cTab);
        buildJobTab(tJob, cTab);
        buildIOTab(tIO, cTab);
        buildVarTab(tVar, cTab);
        buildSetupTab(tSet, cTab);
        buildDataTab(tDat, cTab);
        buildLabTab(tLab, cTab);
        buildLogTab(tLog, cTab);
        UI.tabs.SelectedTab = tJob;
    end

    function buildJogPanel(parent)
        cJ = [0.19 0.22 0.27];
        pJog = uipanel('Parent', parent, ...
            'Title', '3. JOG KHOP (S-L-U-R-B-T) & JOG DE-CAC (X-Y-Z-Rx-Ry-Rz)  [JOINT: nut X..Rz = J1..J6]', ...
            'FontWeight', 'bold', 'ForegroundColor', [0.75 0.90 1.0], 'BackgroundColor', cJ, ...
            'Units', 'normalized', 'Position', [0.012 0.508 0.976 0.247]);

        UI.sldJoint = gobjects(1, 6);
        UI.edtJoint = gobjects(1, 6);
        for jj = 1:6
            yP = 0.845 - (jj-1)*0.135;
            limJ = S.jointLimitsDeg(jj, :);
            mkTxt(pJog, sprintf('%s:', S.jointNames{jj}), [0.010 yP 0.095 0.12], 'w', cJ, 8, 'left');
            mkBtn(pJog, '-', [0.108 yP 0.045 0.12], [0.28 0.33 0.42], @(~,~) onStepJoint(jj, -1), 9);
            UI.sldJoint(jj) = uicontrol('Parent', pJog, 'Style', 'slider', ...
                'Min', limJ(1), 'Max', limJ(2), 'Value', S.qDeg(1, jj), ...
                'SliderStep', [1/(limJ(2)-limJ(1)), 10/(limJ(2)-limJ(1))], ...
                'Units', 'normalized', 'Position', [0.156 yP 0.235 0.12], ...
                'Tooltip', sprintf('Gioi han mem: [%.0f, %.0f] deg', limJ(1), limJ(2)), ...
                'Callback', @(src,~) onSliderJoint(jj, src.Value));
            mkBtn(pJog, '+', [0.395 yP 0.045 0.12], [0.28 0.33 0.42], @(~,~) onStepJoint(jj, +1), 9);
            UI.edtJoint(jj) = mkEdit(pJog, sprintf('%.1f', S.qDeg(1, jj)), [0.443 yP 0.082 0.12], ...
                @(src,~) onEditJoint(jj, src.String), [0.4 1 0.7]);
        end

        yR = 0.035;
        mkTxt(pJog, 'EXTA(°):', [0.010 yR 0.095 0.12], [1 0.85 0.35], cJ, 8, 'left');
        mkBtn(pJog, '-45', [0.108 yR 0.045 0.12], [0.35 0.30 0.20], @(~,~) onSetRotary(S.rotaryAngleDeg - 45), 7.5);
        UI.sldRotary = uicontrol('Parent', pJog, 'Style', 'slider', 'Min', -180, 'Max', 180, 'Value', 0, ...
            'Units', 'normalized', 'Position', [0.156 yR 0.235 0.12], ...
            'Callback', @(src,~) onSetRotary(src.Value));
        mkBtn(pJog, '+45', [0.395 yR 0.045 0.12], [0.35 0.30 0.20], @(~,~) onSetRotary(S.rotaryAngleDeg + 45), 7.5);
        UI.edtRotary = mkEdit(pJog, '0.0', [0.443 yR 0.082 0.12], ...
            @(src,~) onSetRotary(str2double(src.String)), [1 0.85 0.35]);

        cartAx = {'X', 'Y', 'Z', 'Rx', 'Ry', 'Rz'};
        cartCol = {[0.70 0.22 0.22], [0.20 0.55 0.28], [0.20 0.38 0.72], ...
                   [0.55 0.32 0.20], [0.25 0.48 0.42], [0.42 0.28 0.62]};
        UI.btnCartNeg = gobjects(1, 6);
        UI.btnCartPos = gobjects(1, 6);
        for cc = 1:6
            rI = mod(cc-1, 3);
            cI = floor((cc-1)/3);
            xB = 0.535 + cI * 0.232;
            yB = 0.80 - rI * 0.165;
            UI.btnCartNeg(cc) = mkBtn(pJog, [cartAx{cc}, '-'], [xB, yB, 0.112, 0.145], cartCol{cc}, ...
                @(~,~) onCartesianJog(cc, -1), 8.5);
            UI.btnCartPos(cc) = mkBtn(pJog, [cartAx{cc}, '+'], [xB + 0.116, yB, 0.112, 0.145], cartCol{cc}, ...
                @(~,~) onCartesianJog(cc, +1), 8.5);
        end

        UI.btnGrip = mkBtn(pJog, 'OT#1 HUT: OFF', [0.535 0.255 0.148 0.15], [0.35 0.35 0.40], @onToggleGripper, 7.8);
        mkBtn(pJog, 'HOME POS', [0.687 0.255 0.148 0.15], [0.28 0.42 0.58], @onGoHome, 7.8);
        mkBtn(pJog, '+MOVJ -> JOB', [0.839 0.255 0.153 0.15], [0.18 0.48 0.72], @(~,~) onTeachMove('MOVJ'), 7.8);
        UI.btnConv1 = mkBtn(pJog, 'BT1: OFF', [0.535 0.035 0.095 0.15], [0.14 0.40 0.28], @(~,~) onToggleOutputBtn(3), 7.5);
        UI.btnConv2 = mkBtn(pJog, 'BT2: OFF', [0.634 0.035 0.095 0.15], [0.10 0.36 0.45], @(~,~) onToggleOutputBtn(4), 7.5);
        mkBtn(pJog, 'CAP PHOI', [0.733 0.035 0.100 0.15], [0.55 0.38 0.18], @onResetSample, 7.5);
        UI.chkKeyJog = mkChk(pJog, 'Jog phim', [0.840 0.045 0.155 0.13], S.keyJog, @onToggleKeyJog, cJ);
        UI.chkKeyJog.Tooltip = sprintf(['Giu phim de jog lien tuc:\n 1..6 = truc +, Q W E R T Y = truc -\n', ...
            ' 7 / U = EXTA +/-, ESC = HOLD\n(JOINT: J1..J6, cac he khac: X Y Z Rx Ry Rz)']);
    end

    function buildJobTab(t, cBG)
        UI.lblJobName = mkTxt(t, 'JOB: ---', [0.010 0.925 0.30 0.06], [1 0.85 0.35], cBG, 9, 'left');
        cG = [0.32 0.36 0.44];
        mkBtn(t, 'NEW',       [0.315 0.925 0.080 0.065], cG, @onNewJob, 7.8);
        mkBtn(t, 'LOAD .JBI', [0.398 0.925 0.100 0.065], cG, @onLoadJBIFile, 7.8);
        mkBtn(t, 'SAVE .JBI', [0.501 0.925 0.100 0.065], cG, @onSaveJBIFile, 7.8);
        mkBtn(t, 'MAU LAB',   [0.604 0.925 0.090 0.065], cG, @onLoadDefaultInform, 7.8);
        mkBtn(t, 'CHECK',     [0.697 0.925 0.085 0.065], [0.30 0.45 0.30], @onCheckJob, 7.8);
        UI.btnTextMode = mkBtn(t, 'CHE DO TEXT', [0.785 0.925 0.205 0.065], [0.40 0.32 0.50], @onToggleTextMode, 7.8);

        UI.lstJob = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
            'FontName', 'Consolas', 'FontSize', 9, ...
            'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.88 0.96 0.88], ...
            'Units', 'normalized', 'Position', [0.010 0.300 0.640 0.615], ...
            'Callback', @onListSelect);
        UI.edtText = uicontrol('Parent', t, 'Style', 'edit', 'Max', 2, 'Min', 0, 'String', {''}, ...
            'FontName', 'Consolas', 'FontSize', 9, ...
            'BackgroundColor', [0.10 0.08 0.13], 'ForegroundColor', [0.95 0.90 0.80], ...
            'HorizontalAlignment', 'left', 'Visible', 'off', ...
            'Units', 'normalized', 'Position', [0.010 0.300 0.640 0.615]);

        % Cot ben phai: Day diem & sua dong
        xR = 0.658; wF = 0.332; wH = 0.163;
        mkTxt(t, 'DAY DIEM (chen SAU con tro):', [xR 0.865 wF 0.05], [0.8 0.9 1], cBG, 7.8, 'left');
        mkBtn(t, '+ MOVJ', [xR 0.785 wH 0.075], [0.18 0.48 0.72], @(~,~) onTeachMove('MOVJ'), 8);
        mkBtn(t, '+ MOVL', [xR+wH+0.006 0.785 wH 0.075], [0.16 0.58 0.45], @(~,~) onTeachMove('MOVL'), 8);
        mkBtn(t, '+ MOVC', [xR 0.705 wH 0.075], [0.20 0.50 0.55], @(~,~) onTeachMove('MOVC'), 8);
        mkBtn(t, '+ MOVL P', [xR+wH+0.006 0.705 wH 0.075], [0.22 0.45 0.38], @(~,~) onTeachMove('MOVLP'), 8);
        mkTxt(t, 'VJ=', [xR 0.630 0.040 0.055], 'w', cBG, 7.5, 'left');
        UI.edtVJ = mkEdit(t, sprintf('%.2f', S.vjTeach), [xR+0.040 0.630 0.065 0.065], '', [0.4 1 0.7]);
        mkTxt(t, 'V=', [xR+0.110 0.630 0.030 0.055], 'w', cBG, 7.5, 'left');
        UI.edtV = mkEdit(t, sprintf('%.1f', S.vTeach), [xR+0.140 0.630 0.065 0.065], '', [0.4 1 0.7]);
        mkTxt(t, 'PL', [xR+0.210 0.630 0.030 0.055], 'w', cBG, 7.5, 'left');
        UI.popPL = uicontrol('Parent', t, 'Style', 'popupmenu', 'String', {'-', '0', '1', '2', '3', '4'}, ...
            'Value', 1, 'FontSize', 8, 'Units', 'normalized', 'Position', [xR+0.240 0.630 0.092 0.065]);
        mkBtn(t, 'MODIFY POS (ghi de diem)', [xR 0.545 wF 0.075], [0.62 0.42 0.12], @onModifyPos, 8);
        mkBtn(t, 'XOA DONG', [xR 0.462 wH 0.075], [0.62 0.22 0.22], @onDeleteLine, 8);
        mkBtn(t, 'UNDO',     [xR+wH+0.006 0.462 wH 0.075], [0.38 0.38 0.45], @onUndo, 8);
        mkBtn(t, 'DONG LEN', [xR 0.380 wH 0.075], [0.30 0.34 0.42], @(~,~) onMoveLine(-1), 8);
        mkBtn(t, 'DONG XUONG', [xR+wH+0.006 0.380 wH 0.075], [0.30 0.34 0.42], @(~,~) onMoveLine(+1), 8);
        mkBtn(t, 'CON TRO -> 0000', [xR 0.300 wF 0.072], [0.25 0.32 0.45], @(~,~) setCursor(1), 8);

        % Dong soan lenh
        UI.popTemplate = uicontrol('Parent', t, 'Style', 'popupmenu', 'String', getInstructionTemplates(), ...
            'Value', 1, 'FontName', 'Consolas', 'FontSize', 8, 'Units', 'normalized', ...
            'Position', [0.010 0.215 0.300 0.070], 'Callback', @onTemplate);
        UI.edtLine = mkEdit(t, '', [0.315 0.215 0.435 0.072], '', [0.95 0.95 0.70]);
        UI.edtLine.FontName = 'Consolas';
        UI.edtLine.HorizontalAlignment = 'left';
        mkBtn(t, 'CHEN', [0.755 0.215 0.115 0.072], [0.20 0.52 0.35], @onInsertLine, 8);
        mkBtn(t, 'SUA',  [0.875 0.215 0.115 0.072], [0.55 0.45 0.20], @onModifyLine, 8);

        UI.lblExecLine = uicontrol('Parent', t, 'Style', 'text', ...
            'String', 'LINE [0000]: NOP', 'FontName', 'Consolas', 'FontSize', 8.2, 'FontWeight', 'bold', ...
            'BackgroundColor', [0.10 0.20 0.28], 'ForegroundColor', [0.45 0.90 1.0], ...
            'HorizontalAlignment', 'left', 'Units', 'normalized', 'Position', [0.010 0.140 0.980 0.062]);

        mkBtn(t, '<< BWD', [0.010 0.020 0.120 0.105], [0.30 0.36 0.50], @onBwd, 8.5);
        mkBtn(t, 'FWD >>', [0.135 0.020 0.120 0.105], [0.20 0.52 0.72], @onFwd, 8.5);
        mkTxt(t, 'CHU KY:', [0.262 0.045 0.085 0.055], 'w', cBG, 7.8, 'left');
        UI.popCycle = uicontrol('Parent', t, 'Style', 'popupmenu', ...
            'String', {'STEP (1 lenh)', '1 CYCLE', 'AUTO (lien tuc)'}, 'Value', 2, ...
            'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
            'Position', [0.348 0.030 0.200 0.085], 'Callback', @onChangeCycle);
        mkBtn(t, 'START (PLAY)', [0.555 0.020 0.225 0.105], [0.12 0.62 0.30], @onStart, 8.5);
        mkBtn(t, 'HOLD', [0.785 0.020 0.205 0.105], [0.75 0.25 0.20], @onHold, 8.5);
    end

    function buildIOTab(t, cBG)
        outNames = getOutputNames();
        inNames = getInputNames();
        mkTxt(t, 'DAU RA OT# (bam de bat/tat - chi TEACH)', [0.010 0.915 0.485 0.07], [1 0.85 0.35], cBG, 8, 'left');
        mkTxt(t, 'DAU VAO IN# (bam de FORCE: tu dong > ON > OFF)', [0.510 0.915 0.485 0.07], [0.5 0.9 1], cBG, 8, 'left');
        UI.btnOut = gobjects(1, 8);
        UI.btnIn = gobjects(1, 8);
        for io = 1:8
            yI = 0.825 - (io-1)*0.090;
            UI.btnOut(io) = uicontrol('Parent', t, 'Style', 'pushbutton', ...
                'String', sprintf('OT#(%d) %s', io, outNames{io}), 'FontName', 'Consolas', ...
                'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'left', ...
                'BackgroundColor', [0.30 0.30 0.34], 'ForegroundColor', 'w', ...
                'Units', 'normalized', 'Position', [0.010 yI 0.485 0.080], ...
                'Callback', @(~,~) onToggleOutputBtn(io));
            UI.btnIn(io) = uicontrol('Parent', t, 'Style', 'pushbutton', ...
                'String', sprintf('IN#(%d) %s', io, inNames{io}), 'FontName', 'Consolas', ...
                'FontSize', 8, 'FontWeight', 'bold', 'HorizontalAlignment', 'left', ...
                'BackgroundColor', [0.30 0.30 0.34], 'ForegroundColor', 'w', ...
                'Units', 'normalized', 'Position', [0.505 yI 0.485 0.080], ...
                'Callback', @(~,~) onCycleForceInput(io));
        end
        UI.btnDoor = mkBtn(t, 'CUA AN TOAN: DONG', [0.010 0.020 0.320 0.095], [0.20 0.50 0.30], @onToggleDoor, 8);
        UI.btnAnalyzer = mkBtn(t, 'MAY PT: SAN SANG', [0.338 0.020 0.320 0.095], [0.20 0.45 0.55], @onToggleAnalyzer, 8);
        mkBtn(t, 'XOA KHAY LAB (0/6)', [0.666 0.020 0.324 0.095], [0.45 0.32 0.20], @onResetRack, 8);
    end

    function buildVarTab(t, cBG)
        mkTxt(t, 'BIEN VI TRI JOB  (C: goc khop deg | P: X,Y,Z mm, Rx,Ry,Rz deg - WORLD)', ...
            [0.010 0.925 0.980 0.06], [1 0.85 0.35], cBG, 8, 'left');
        UI.lstVars = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
            'FontName', 'Consolas', 'FontSize', 8.5, ...
            'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.85 0.95 1.0], ...
            'Units', 'normalized', 'Position', [0.010 0.330 0.600 0.590], 'Callback', @onVarSelect);
        xB = 0.620; wB = 0.370;
        mkBtn(t, 'DI TOI (MOVJ)', [xB 0.840 wB 0.075], [0.18 0.48 0.72], @(~,~) onGoToVar('MOVJ'), 8);
        mkBtn(t, 'DI TOI (MOVL)', [xB 0.758 wB 0.075], [0.16 0.58 0.45], @(~,~) onGoToVar('MOVL'), 8);
        mkBtn(t, 'GHI DE = TU THE HIEN TAI', [xB 0.676 wB 0.075], [0.62 0.42 0.12], @onOverwriteVar, 8);
        mkBtn(t, '+ BIEN P MOI (TCP)', [xB 0.594 wB 0.075], [0.22 0.45 0.38], @(~,~) onNewVar('P'), 8);
        mkBtn(t, '+ BIEN C MOI (KHOP)', [xB 0.512 wB 0.075], [0.25 0.40 0.55], @(~,~) onNewVar('C'), 8);
        UI.edtVarVal = mkEdit(t, '', [xB 0.420 wB 0.075], '', [0.95 0.95 0.70]);
        UI.edtVarVal.FontName = 'Consolas';
        mkBtn(t, 'CAP NHAT GIA TRI', [xB 0.335 wB 0.075], [0.40 0.36 0.50], @onEditVarValue, 8);

        mkTxt(t, 'THANH GHI (I: so nguyen, B: byte, R: so thuc)', [0.010 0.262 0.600 0.06], [0.5 0.9 1], cBG, 8, 'left');
        UI.lstRegs = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
            'FontName', 'Consolas', 'FontSize', 8.5, ...
            'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.95 0.85 1.0], ...
            'Units', 'normalized', 'Position', [0.010 0.020 0.600 0.240], 'Callback', @onRegSelect);
        UI.edtReg = mkEdit(t, 'I000=0', [xB 0.150 wB 0.080], '', [0.95 0.95 0.70]);
        UI.edtReg.FontName = 'Consolas';
        mkBtn(t, 'GAN GIA TRI (vd: I001=5)', [xB 0.040 wB 0.090], [0.40 0.36 0.50], @onSetRegister, 8);
    end

    function buildSetupTab(t, cBG)
        cH = [1 0.85 0.35];
        mkTxt(t, 'TOOL#0 - Diem TCP so voi mat bich tool0 (mm)', [0.010 0.915 0.980 0.06], cH, cBG, 8, 'left');
        lblT = {'X', 'Y', 'Z'};
        UI.edtTool = gobjects(1, 3);
        for kt = 1:3
            mkTxt(t, [lblT{kt} '='], [0.010 + (kt-1)*0.165, 0.835, 0.035, 0.06], 'w', cBG, 8, 'left');
            UI.edtTool(kt) = mkEdit(t, sprintf('%.1f', S.toolOffsetMM(kt)), ...
                [0.045 + (kt-1)*0.165, 0.835, 0.120, 0.07], '', [0.4 1 0.7]);
        end
        mkBtn(t, 'AP DUNG TOOL', [0.510 0.835 0.240 0.075], [0.25 0.45 0.60], @onApplyTool, 8);
        mkBtn(t, 'MAC DINH (Z=50)', [0.755 0.835 0.235 0.075], [0.32 0.36 0.44], @onDefaultTool, 8);

        mkTxt(t, 'USER#1 - Goc toa do (mm) & goc xoay Rz (deg) so voi WORLD', [0.010 0.745 0.980 0.06], cH, cBG, 8, 'left');
        lblU = {'X', 'Y', 'Z', 'Rz'};
        UI.edtUF = gobjects(1, 4);
        for ku = 1:4
            mkTxt(t, [lblU{ku} '='], [0.010 + (ku-1)*0.125, 0.665, 0.035, 0.06], 'w', cBG, 8, 'left');
            UI.edtUF(ku) = mkEdit(t, sprintf('%.1f', S.userFrameDef(ku)), ...
                [0.042 + (ku-1)*0.125, 0.665, 0.080, 0.07], '', [0.4 1 0.7]);
        end
        mkBtn(t, 'AP DUNG USER#1', [0.510 0.665 0.480 0.075], [0.25 0.45 0.60], @onApplyUserFrame, 8);
        mkTxt(t, 'Day USER#1 bang 3 diem (TCP robot dang chon):', [0.010 0.585 0.980 0.06], [0.8 0.9 1], cBG, 7.8, 'left');
        mkBtn(t, 'DAY ORG', [0.010 0.500 0.235 0.075], [0.45 0.30 0.25], @(~,~) onTeachUFPoint(1), 8);
        mkBtn(t, 'DAY XX',  [0.250 0.500 0.235 0.075], [0.55 0.25 0.25], @(~,~) onTeachUFPoint(2), 8);
        mkBtn(t, 'DAY XY',  [0.490 0.500 0.235 0.075], [0.25 0.50 0.30], @(~,~) onTeachUFPoint(3), 8);
        mkBtn(t, 'TINH UF#1', [0.730 0.500 0.260 0.075], [0.20 0.40 0.70], @onCalcUserFrame, 8);
        UI.lblUFPts = mkTxt(t, 'ORG: ---   XX: ---   XY: ---', [0.010 0.430 0.980 0.06], [0.75 0.85 0.95], cBG, 7.8, 'left');
        UI.lblUFPts.FontName = 'Consolas';

        mkTxt(t, 'HOME / AN TOAN', [0.010 0.350 0.980 0.06], cH, cBG, 8, 'left');
        mkBtn(t, 'DAT HOME = TU THE HIEN TAI', [0.010 0.265 0.485 0.075], [0.40 0.36 0.50], @onSetHome, 8);
        mkBtn(t, 'VE HOME CA 2 ROBOT', [0.505 0.265 0.485 0.075], [0.28 0.42 0.58], @onHomeAll, 8);
        UI.chkZone2 = mkChk(t, 'Vung giao thoa quanh Truc A (Cube)', [0.010 0.185 0.485 0.065], S.zoneEnable, @onToggleSafety, cBG);
        UI.chkColl = mkChk(t, 'Phat hien va cham R1 - R2', [0.505 0.185 0.485 0.065], S.collEnable, @onToggleSafety, cBG);
        UI.chkEnv = mkChk(t, 'Va cham moi truong (ban, bang tai, Truc A, khay, may PT, tu, cot den, vach kinh, phoi)', ...
            [0.010 0.115 0.980 0.065], S.envCollEnable, @onToggleSafety, cBG);
        mkBtn(t, 'RESET TOAN BO CELL (robot, phoi, I/O, bien)', [0.010 0.020 0.980 0.085], [0.55 0.25 0.20], @onResetCell, 8.5);
    end

    function buildDataTab(t, cBG)
        cH = [1 0.85 0.35];
        mkTxt(t, 'DONG HO MO PHONG CO DINH (buoc 20 ms) & GHI DU LIEU', [0.010 0.915 0.980 0.06], cH, cBG, 8, 'left');
        mkTxt(t, 'Toc do mo phong:', [0.010 0.835 0.200 0.06], 'w', cBG, 8, 'left');
        UI.popSim = uicontrol('Parent', t, 'Style', 'popupmenu', ...
            'String', {'Thoi gian thuc (1x)', 'Nhanh 2x', 'Nhanh 5x', 'Toi da (khong cho)'}, 'Value', 1, ...
            'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
            'Position', [0.215 0.835 0.300 0.070], 'Callback', @onSimSpeed);
        UI.chkRec = mkChk(t, 'Ghi du lieu khi robot chay (50 mau/s)', [0.530 0.840 0.460 0.065], S.recOn, @onToggleRec, cBG);
        UI.lblSimInfo = mkTxt(t, '', [0.010 0.745 0.980 0.065], [0.55 0.90 1.0], [0.08 0.12 0.16], 8, 'left');
        UI.lblSimInfo.FontName = 'Consolas';
        mkBtn(t, 'VE DO THI', [0.010 0.640 0.320 0.090], [0.18 0.48 0.72], @onPlotData, 8.5);
        mkBtn(t, 'XUAT CSV', [0.340 0.640 0.320 0.090], [0.20 0.52 0.35], @onExportCSV, 8.5);
        mkBtn(t, 'XOA DU LIEU', [0.670 0.640 0.320 0.090], [0.45 0.32 0.30], @onClearRec, 8.5);
        info = {
            'Thoi gian chu ky va du lieu deu tinh theo DONG HO MO PHONG: cung mot job luon cho cung ket qua, du may tinh nhanh hay cham.'
            'Toc do mo phong chi doi toc do hien thi (1x = thoi gian thuc), khong doi ket qua do.'
            'Cot CSV: t_s, line (dong lenh), robot, R1_J1..J6, R2_J1..J6 (deg), R1/R2 X Y Z (mm, WORLD), EXTA, OT1..8, IN1..8, vi tri phoi mau (mm).'
            'Du lieu duoc ghi khi chay job (START / FWD / BWD) va khi robot tu di chuyen (HOME, DI TOI); jog tay khong ghi.'
        };
        mkTxt(t, info, [0.010 0.030 0.980 0.590], [0.80 0.85 0.90], cBG, 8, 'left');
    end

    function buildLabTab(t, cBG)
        ex = getLabExercises(S.lab3Target, S.lab3Baseline);
        mkTxt(t, 'Bai:', [0.010 0.925 0.050 0.06], [1 0.85 0.35], cBG, 8, 'left');
        UI.popLab = uicontrol('Parent', t, 'Style', 'popupmenu', 'String', {ex.title}, 'Value', 1, ...
            'FontSize', 8, 'FontWeight', 'bold', 'Units', 'normalized', ...
            'Position', [0.060 0.925 0.480 0.068], 'Callback', @onLabSelect);
        mkTxt(t, 'Ho ten/MSSV:', [0.550 0.925 0.140 0.06], 'w', cBG, 8, 'left');
        UI.edtStudent = mkEdit(t, '', [0.690 0.925 0.300 0.068], '', [0.95 0.95 0.70]);
        UI.lblLabDesc = mkTxt(t, ex(1).desc, [0.010 0.430 0.980 0.485], [0.85 0.90 0.95], [0.10 0.13 0.17], 8, 'left');
        UI.lblLabDesc.FontWeight = 'normal';
        mkBtn(t, 'BAT DAU BAI', [0.010 0.330 0.235 0.085], [0.18 0.55 0.32], @onLabStart, 8.5);
        mkBtn(t, 'CHAM DIEM', [0.255 0.330 0.235 0.085], [0.20 0.45 0.72], @onLabGrade, 8.5);
        mkBtn(t, 'XUAT BAO CAO', [0.500 0.330 0.235 0.085], [0.40 0.36 0.50], @onLabReport, 8.5);
        mkBtn(t, 'KET THUC BAI', [0.745 0.330 0.245 0.085], [0.45 0.32 0.30], @onLabEnd, 8.5);
        UI.lblLabScore = mkTxt(t, 'Chon bai roi nhan BAT DAU BAI de thiet lap phong thi nghiem.', ...
            [0.010 0.255 0.980 0.060], [1 0.85 0.35], cBG, 8.5, 'left');
        UI.lstLabResult = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
            'FontName', 'Consolas', 'FontSize', 8.5, ...
            'BackgroundColor', [0.08 0.10 0.13], 'ForegroundColor', [0.85 0.95 0.85], ...
            'Units', 'normalized', 'Position', [0.010 0.020 0.980 0.230]);
    end

    function buildLogTab(t, ~)
        UI.lstLog = uicontrol('Parent', t, 'Style', 'listbox', 'String', {''}, 'Value', 1, ...
            'FontName', 'Consolas', 'FontSize', 8.5, ...
            'BackgroundColor', [0.08 0.08 0.10], 'ForegroundColor', [1.0 0.85 0.80], ...
            'Units', 'normalized', 'Position', [0.010 0.140 0.980 0.840]);
        mkBtn(t, 'RESET ALARM', [0.010 0.020 0.320 0.100], [0.55 0.22 0.22], @onResetAlarm, 8.5);
        mkBtn(t, 'XOA LOG', [0.340 0.020 0.320 0.100], [0.32 0.36 0.44], @onClearLog, 8.5);
        mkBtn(t, 'XUAT LOG (.txt)', [0.670 0.020 0.320 0.100], [0.32 0.36 0.44], @onExportLog, 8.5);
    end

    % =====================================================================
    % TRANG THAI, ALARM, LOG
    % =====================================================================
    function setStatus(msg, level, doLog)
        if nargin < 2, level = 'ok'; end
        if nargin < 3, doLog = ~strcmp(level, 'ok'); end
        if isempty(fig) || ~isvalid(fig), return; end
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
        if doLog
            logEvent(msg);
        end
    end

    function logEvent(msg)
        stamp = char(datetime('now', 'Format', 'HH:mm:ss'));
        S.log = [{sprintf('%s  %s', stamp, msg)}; S.log(:)];
        if numel(S.log) > 400
            S.log = S.log(1:400);
        end
        refreshLogList();
    end

    function refreshLogList()
        if ~isfield(UI, 'lstLog') || ~isvalid(UI.lstLog), return; end
        if isempty(S.log)
            UI.lstLog.String = {''};
        else
            UI.lstLog.String = S.log;
        end
        UI.lstLog.Value = 1;
    end

    function raiseAlarm(code, msg)
        S.alarm = sprintf('AL%04d %s', code, msg);
        S.holdReq = true;
        if S.lab.id > 0
            S.lab.alarms = S.lab.alarms + 1;
        end
        if S.running && ~isempty(S.lastRun)
            S.lastRun.alarms = S.lastRun.alarms + 1;
        end
        setStatus(['[ALARM ', S.alarm, ']  -> Khac phuc roi nhan RESET'], 'err');
        updateAll();
    end

    function onResetAlarm(~, ~)
        if S.eStop
            setStatus('[RESET] Phai nha E-STOP (RESET E-STOP) truoc.', 'warn', false);
            return;
        end
        if isempty(S.alarm)
            setStatus('[RESET] Khong co alarm dang hoat dong.', 'ok');
            return;
        end
        logEvent(['RESET alarm: ', S.alarm]);
        S.alarm = '';
        hideHitBox();
        S.holdReq = false;
        setStatus('[RESET] Da xoa alarm. Nhan START de chay tiep tu dong hien tai.', 'ok');
        updateAll();
    end

    function onClearLog(~, ~)
        S.log = {};
        refreshLogList();
    end

    function onExportLog(~, ~)
        [fName, fPath] = uiputfile({'*.txt', 'Text (*.txt)'}, 'Xuat lich su ALARM/LOG', ...
            fullfile(S.jobDir, 'PENDANT_LOG.txt'));
        if isequal(fName, 0), return; end
        writeLinesToFile(fullfile(fPath, fName), flipud(S.log(:)));
        setStatus(['[LOG] Da xuat lich su ra: ', fName], 'ok');
    end

    function ok = checkReady()
        ok = false;
        if S.eStop
            setStatus('[E-STOP ACTIVE] He thong dang DUNG KHAN CAP! Nhan RESET E-STOP de mo khoa.', 'err', false);
            return;
        end
        if ~isempty(S.alarm)
            setStatus(['[ALARM] ', S.alarm, ' - nhan RESET truoc.'], 'err', false);
            return;
        end
        if ~S.servoOn
            setStatus('[SERVO OFF] Vui long bat SERVO ON truoc khi dieu khien robot!', 'warn', false);
            return;
        end
        ok = true;
    end

    function b = isBusy()
        b = S.running || S.busy;
    end

    function ok = canJog()
        ok = false;
        if isBusy()
            setStatus('[BUSY] Robot dang chuyen dong - nhan HOLD truoc.', 'warn', false);
            return;
        end
        if ~strcmp(S.mode, 'TEACH')
            setStatus('[PLAY MODE] Chuyen sang TEACH de jog / day diem / sua job.', 'warn', false);
            return;
        end
        ok = checkReady();
    end

    function ok = canEdit()
        ok = false;
        if isBusy()
            setStatus('[BUSY] Khong the sua Job khi dang chay - nhan HOLD truoc.', 'warn', false);
            return;
        end
        if ~strcmp(S.mode, 'TEACH')
            setStatus('[PLAY MODE] Chi sua Job trong che do TEACH.', 'warn', false);
            return;
        end
        ok = true;
    end

    % =====================================================================
    % E-STOP / SERVO / CHE DO / ROBOT / TOA DO / TOC DO
    % =====================================================================
    function onToggleEStop(~, ~)
        S.eStop = ~S.eStop;
        if S.eStop
            S.holdReq = true;
            S.servoOn = false;
            UI.btnEStop.String = 'RESET E-STOP';
            UI.btnEStop.BackgroundColor = [1.0 0.35 0.0];
            setStatus('[EMERGENCY STOP] Da ngat Servo, dung chuong trinh va bang tai!', 'err');
        else
            UI.btnEStop.String = 'E-STOP';
            UI.btnEStop.BackgroundColor = [0.85 0.12 0.12];
            setStatus('[E-STOP CLEARED] Hay nhan SERVO ON de tiep tuc.', 'warn');
        end
        updateServoButton();
        updateAll();
    end

    function onToggleServo(~, ~)
        if S.eStop
            setStatus('[LOCKED] Phai nha nut E-STOP truoc khi bat Servo!', 'err', false);
            return;
        end
        S.servoOn = ~S.servoOn;
        if S.servoOn
            setStatus('[SERVO ON] Dong co 2 Robot da kich hoat.', 'ok');
        else
            S.holdReq = true;
            setStatus('[SERVO OFF] Da ngat nguon Servo.', 'warn');
        end
        updateServoButton();
        updateAll();
    end

    function updateServoButton()
        if S.servoOn
            UI.btnServo.String = 'SERVO: ON';
            UI.btnServo.BackgroundColor = [0.12 0.68 0.28];
        else
            UI.btnServo.String = 'SERVO: OFF';
            UI.btnServo.BackgroundColor = [0.45 0.45 0.45];
        end
    end

    function onSetMode(m)
        if isBusy()
            setStatus('[MODE] Nhan HOLD va doi robot dung truoc khi doi che do.', 'warn', false);
            return;
        end
        if strcmp(S.mode, m), return; end
        S.mode = m;
        S.holdReq = false;
        updateModeButtons();
        if strcmp(m, 'PLAY')
            setStatus('[PLAY] Jog bi khoa. Chon CHU KY roi nhan START de chay tu dong con tro.', 'ok');
        else
            setStatus('[TEACH] Cho phep Jog, day diem, sua Job, FWD/BWD.', 'ok');
        end
        logEvent(['Chuyen che do: ', m]);
        updateAll();
    end

    function updateModeButtons()
        if strcmp(S.mode, 'TEACH')
            UI.btnTeach.BackgroundColor = [0.92 0.58 0.12]; UI.btnTeach.ForegroundColor = 'k';
            UI.btnPlay.BackgroundColor = [0.26 0.30 0.38];  UI.btnPlay.ForegroundColor = 'w';
            UI.btnStart.BackgroundColor = [0.18 0.32 0.24];
        else
            UI.btnTeach.BackgroundColor = [0.26 0.30 0.38]; UI.btnTeach.ForegroundColor = 'w';
            UI.btnPlay.BackgroundColor = [0.15 0.75 0.35];  UI.btnPlay.ForegroundColor = 'k';
            UI.btnStart.BackgroundColor = [0.10 0.62 0.28];
        end
    end

    function onChangeRobot(src, ~)
        if isBusy()
            src.Value = S.activeRobot;
            setStatus('[BUSY] Khong doi robot khi dang chuyen dong.', 'warn', false);
            return;
        end
        S.activeRobot = src.Value;
        setStatus(sprintf('[SWITCH ROBOT] Dang dieu khien ROBOT %d (R%d).', S.activeRobot, S.activeRobot), 'ok');
        updateAll();
    end

    function onChangeRobotIdx(r)
        UI.popRobot.Value = r;
        onChangeRobot(UI.popRobot, []);
    end

    function onSelectCoord(modeStr)
        S.coordMode = modeStr;
        updateCoordButtons();
        setStatus(sprintf('[COORD] He toa do Jog: %s', modeStr), 'ok');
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
        S.spdLevel = src.Value;
        names = {'INCH', 'LOW', 'MED', 'HIGH'};
        [dJ, dL] = getJogSteps();
        setStatus(sprintf('[SPEED] Toc do tay %s: buoc %.1f deg / %.1f mm moi lan nhan.', ...
            names{S.spdLevel}, dJ, dL*1000), 'ok');
        updateAll();
    end

    function onChangeOvr(src, ~)
        vals = [10 25 50 75 100];
        S.ovrPct = vals(src.Value);
        setStatus(sprintf('[OVERRIDE] Toc do PLAY = %d%% toc do lap trinh.', S.ovrPct), 'ok');
        updateAll();
    end

    function setOverride(p)
        vals = [10 25 50 75 100];
        [~, k] = min(abs(vals - p));
        UI.popOvr.Value = k;
        S.ovrPct = vals(k);
    end

    function onChangeCycle(src, ~)
        modes = {'STEP', '1CYCLE', 'AUTO'};
        S.cycleMode = modes{src.Value};
        setStatus(['[CHU KY] Che do chay: ', S.cycleMode], 'ok');
        updateAll();
    end

    function setCycleMode(m)
        modes = {'STEP', '1CYCLE', 'AUTO'};
        k = find(strcmpi(modes, m), 1);
        if isempty(k), return; end
        UI.popCycle.Value = k;
        S.cycleMode = modes{k};
    end

    % =====================================================================
    % HIEN THI 3D / CAMERA CHUOT
    % =====================================================================
    function onToggleDisplay(~, ~)
        S.showSafetyGlass = logical(UI.chkGlass.Value);
        S.showFrames = logical(UI.chkFrames.Value);
        S.showPath = logical(UI.chkPath.Value);
        S.showZone = logical(UI.chkZone.Value);
        updatePathGraphics();
        updateAll();
    end

    function setView3D(v)
        view(ax, v(1), v(2));
        set(ax, 'CameraViewAngleMode', 'auto');
        refreshLight();
    end

    function refreshLight()
        try
            if isfield(G, 'hLight') && isvalid(G.hLight)
                camlight(G.hLight, 'headlight');
            end
        catch
        end
    end

    function onClearTrail(~, ~)
        S.trail = {zeros(0, 3), zeros(0, 3)};
        set(G.hTrailR1, 'XData', nan, 'YData', nan, 'ZData', nan);
        set(G.hTrailR2, 'XData', nan, 'YData', nan, 'ZData', nan);
        setStatus('[TRAIL] Da xoa vet quy dao 3D.', 'ok');
    end

    function pt = mousePixel()
        figPix = getpixelposition(fig);
        cp = get(fig, 'CurrentPoint');
        pt = cp(1, 1:2) .* figPix(3:4);
    end

    function inside = isOverAxes()
        inside = false;
        try
            pt = mousePixel();
            axPix = getpixelposition(ax, true);
            inside = pt(1) >= axPix(1) && pt(1) <= axPix(1) + axPix(3) && ...
                     pt(2) >= axPix(2) && pt(2) <= axPix(2) + axPix(4);
        catch
        end
    end

    function onMouseDown(~, ~)
        if ~isOverAxes(), return; end
        selType = get(fig, 'SelectionType');
        if strcmp(selType, 'open')
            S.orbitOn = false;
            setView3D([-38 26]);
        elseif strcmp(selType, 'normal')
            S.orbitOn = true;
            S.orbitP0 = mousePixel();
            [az, el] = view(ax);
            S.orbitV0 = [az, el];
        end
    end

    function onMouseMove(~, ~)
        if ~S.orbitOn, return; end
        d = mousePixel() - S.orbitP0;
        az = S.orbitV0(1) - 0.45 * d(1);
        el = max(min(S.orbitV0(2) - 0.45 * d(2), 89), -89);
        view(ax, az, el);
    end

    function onMouseUp(~, ~)
        if S.orbitOn
            S.orbitOn = false;
            refreshLight();
        end
    end

    function onScroll(~, evt)
        if ~isOverAxes(), return; end
        camzoom(ax, 1.12 ^ (-evt.VerticalScrollCount));
    end

    % =====================================================================
    % JOG KHOP / DE-CAC / BAN PHIM
    % =====================================================================
    function [dJ, dL, dR] = getJogSteps()
        jS = [0.2 1.0 3.0 6.0];        % deg moi lan nhan
        lS = [0.5 2.0 6.0 12.0];       % mm moi lan nhan
        rS = [0.2 1.0 3.0 6.0];        % deg moi lan nhan (xoay TCP)
        k = S.spdLevel;
        dJ = jS(k);
        dL = lS(k) / 1000;
        dR = deg2rad(rS(k));
    end

    function onToggleKeyJog(src, ~)
        S.keyJog = logical(src.Value);
        if S.keyJog
            setStatus('[KEY JOG] Giu phim 1..6 (+) / Q W E R T Y (-) de jog, 7/U = EXTA, ESC = HOLD.', 'ok');
        else
            setStatus('[KEY JOG] Da tat jog bang ban phim.', 'ok');
        end
    end

    function onKeyPress(~, evt)
        key = lower(evt.Key);
        if strcmp(key, 'escape')
            onHold([], []);
            return;
        end
        if ~S.keyJog, return; end
        obj = fig.CurrentObject;
        if ~isempty(obj) && isprop(obj, 'Style') && strcmp(obj.Style, 'edit')
            return;
        end
        key = strrep(key, 'numpad', '');
        plusKeys  = {'1', '2', '3', '4', '5', '6'};
        minusKeys = {'q', 'w', 'e', 'r', 't', 'y'};
        k = find(strcmp(plusKeys, key), 1);
        if ~isempty(k), onCartesianJog(k, +1); return; end
        k = find(strcmp(minusKeys, key), 1);
        if ~isempty(k), onCartesianJog(k, -1); return; end
        if strcmp(key, '7')
            onSetRotary(S.rotaryAngleDeg + 2);
        elseif strcmp(key, 'u')
            onSetRotary(S.rotaryAngleDeg - 2);
        end
    end

    function onSliderJoint(jIdx, val)
        if ~canJog()
            updateAll();
            return;
        end
        qNew = S.qDeg(S.activeRobot, :);
        qNew(jIdx) = val;
        applyJogJoints(S.activeRobot, qNew);
    end

    function onStepJoint(jIdx, dirSign)
        if ~canJog(), return; end
        dJ = getJogSteps();
        qNew = S.qDeg(S.activeRobot, :);
        qNew(jIdx) = qNew(jIdx) + dirSign * dJ;
        applyJogJoints(S.activeRobot, qNew);
    end

    function onEditJoint(jIdx, strVal)
        val = str2double(strVal);
        if ~canJog() || isnan(val)
            updateAll();
            return;
        end
        qNew = S.qDeg(S.activeRobot, :);
        qNew(jIdx) = val;
        applyJogJoints(S.activeRobot, qNew);
    end

    function ok = applyJogJoints(rIdx, qNew)
        lim = S.jointLimitsDeg;
        qC = min(max(qNew, lim(:, 1)'), lim(:, 2)');
        hitIdx = find(abs(qC - qNew) > 1e-9, 1);
        [ok, why] = checkSafety(rIdx, qC);
        if ~ok
            setStatus(['[JOG BLOCKED] ', why], 'warn', false);
            updateAll();
            return;
        end
        S.qDeg(rIdx, :) = qC;
        if ~isempty(hitIdx)
            setStatus(sprintf('[SOFT LIMIT] Khop %s cham gioi han [%.0f, %.0f] deg.', ...
                S.jointNames{hitIdx}, lim(hitIdx, 1), lim(hitIdx, 2)), 'warn', false);
        else
            setStatus(sprintf('[JOG JOINT] R%d -> %s', rIdx, sprintf('%.1f ', qC)), 'ok');
        end
        updateAll();
    end

    function onSetRotary(val)
        if isnan(val), return; end
        if isBusy() || ~strcmp(S.mode, 'TEACH') || ~checkReady()
            if ~strcmp(S.mode, 'TEACH')
                setStatus('[PLAY MODE] Chuyen sang TEACH de jog Truc A.', 'warn', false);
            end
            updateAll();
            return;
        end
        newAng = min(max(val, -180), 180);
        rotateTableTo(newAng);
        updateAll();
    end

    function rotateTableTo(newAng)
        oldAng = S.rotaryAngleDeg;
        S.rotaryAngleDeg = newAng;
        if strcmp(S.sampleState, 'rotary')
            pCenter = [0.22, 0.26];
            relVec = S.samplePos(1:2) - pCenter;
            dAng = deg2rad(newAng - oldAng);
            R2d = [cos(dAng), -sin(dAng); sin(dAng), cos(dAng)];
            S.samplePos(1:2) = pCenter + (R2d * relVec')';
        end
    end

    function onCartesianJog(axisIdx, dirSign)
        if strcmp(S.coordMode, 'JOINT')
            onStepJoint(axisIdx, dirSign);
            return;
        end
        if ~canJog(), return; end
        rIdx = S.activeRobot;
        [~, T_tcp] = fkR(rIdx, S.qDeg(rIdx, :));
        [~, dL, dR] = getJogSteps();
        dPos = [0; 0; 0];
        dRot = [0; 0; 0];
        if axisIdx <= 3
            dPos(axisIdx) = dirSign * dL;
        else
            dRot(axisIdx - 3) = dirSign * dR;
        end
        dRm = rpy2rotm_local(dRot(1), dRot(2), dRot(3));
        T_target = T_tcp;
        switch S.coordMode
            case 'WORLD'
                T_target(1:3, 4) = T_tcp(1:3, 4) + dPos;
                T_target(1:3, 1:3) = dRm * T_tcp(1:3, 1:3);
            case 'TOOL'
                T_delta = eye(4);
                T_delta(1:3, 1:3) = dRm;
                T_delta(1:3, 4) = dPos;
                T_target = T_tcp * T_delta;
            case 'USER1'
                Ru = S.T_world_user1(1:3, 1:3);
                T_target(1:3, 4) = T_tcp(1:3, 4) + Ru * dPos;
                T_target(1:3, 1:3) = (Ru * dRm * Ru') * T_tcp(1:3, 1:3);
        end
        [qSol, ok] = ikR(rIdx, T_target, S.qDeg(rIdx, :));
        if ~ok
            setStatus('[IK WARNING] Diem jog vuot tam voi (~350 mm) hoac gioi han khop!', 'warn', false);
            return;
        end
        if max(abs(qSol - S.qDeg(rIdx, :))) > 25
            setStatus('[SINGULARITY] Gan diem ky di - doi tu the bang JOINT roi jog tiep.', 'warn', false);
            return;
        end
        [okS, why] = checkSafety(rIdx, qSol);
        if ~okS
            setStatus(['[JOG BLOCKED] ', why], 'warn', false);
            return;
        end
        S.qDeg(rIdx, :) = qSol;
        setStatus(sprintf('[JOG %s] R%d -> (%.1f, %.1f, %.1f) mm', S.coordMode, rIdx, ...
            T_target(1,4)*1000, T_target(2,4)*1000, T_target(3,4)*1000), 'ok');
        updateAll();
    end

    % =====================================================================
    % DONG HOC (theo TOOL hien tai) & AN TOAN
    % =====================================================================
    function T_base = getRobotBaseTform(rIdx)
        if rIdx == 1
            T_base = S.T_world_r1;
        else
            T_base = S.T_world_r2;
        end
    end

    function [T_links, T_tcp] = fkR(rIdx, qDeg)
        [T_links, T_tcp] = forwardKinematicsMotoMINI(deg2rad(qDeg), getRobotBaseTform(rIdx), S.toolOffsetMM / 1000);
    end

    function [qDeg, ok] = ikR(rIdx, T_goal, qSeedDeg)
        [qRad, ok] = solveIKMotoMINI(T_goal, deg2rad(qSeedDeg), getRobotBaseTform(rIdx), ...
            S.jointLimitsDeg, S.toolOffsetMM / 1000);
        qDeg = rad2deg(qRad);
    end

    function in = inZone(p)
        in = all(abs(p(:)' - S.zoneCenter) <= S.zoneSize / 2);
    end

    % =====================================================================
    % NGOAI VI, I/O, BANG TAI, PHOI MAU
    % =====================================================================
    function onToggleGripper(~, ~)
        onToggleOutputBtn(S.activeRobot);
    end

    function onToggleOutputBtn(n)
        if isBusy()
            setStatus('[BUSY] Khong bat/tat I/O bang tay khi dang chay.', 'warn', false);
            return;
        end
        if ~strcmp(S.mode, 'TEACH')
            setStatus('[PLAY MODE] Chi bat/tat OT# bang tay trong TEACH.', 'warn', false);
            return;
        end
        if S.eStop
            setStatus('[E-STOP] Khong the dieu khien I/O.', 'err', false);
            return;
        end
        names = getOutputNames();
        setOutput(n, ~S.out(n));
        if n == 5 && S.out(5)
            setOutput(5, false);   % OT#5 la xung cap phoi
        end
        if n ~= 1 && n ~= 2
            setStatus(sprintf('[DOUT] OT#(%d) %s = %s', n, names{n}, onOff(S.out(n))), 'ok');
        end
    end

    function setOutput(n, val)
        if n < 1 || n > 8, return; end
        prev = S.out(n);
        S.out(n) = logical(val);
        if S.out(n) && S.running && ~isempty(S.lastRun)
            S.lastRun.outEverOn(n) = true;
        end
        switch n
            case {1, 2}
                handleGripperLogic(n);
            case 5
                if S.out(5) && ~prev
                    spawnSample();
                end
        end
        updateAll();
    end

    function handleGripperLogic(rIdx)
        [~, T_tcp] = fkR(rIdx, S.qDeg(rIdx, :));
        heldBy = 0;
        if strcmp(S.sampleState, 'r1_grip'), heldBy = 1; end
        if strcmp(S.sampleState, 'r2_grip'), heldBy = 2; end
        if S.out(rIdx)
            if heldBy == 0
                tryPickSample(rIdx, T_tcp);
            end
        elseif heldBy == rIdx
            placeSample(rIdx, T_tcp);
        else
            setStatus(sprintf('[DOUT OT#(%d) OFF] R%d tat van hut.', rIdx, rIdx), 'ok');
        end
    end

    function spawnSample()
        S.samplePos = [0.22, -0.32, 0.021];
        S.sampleState = 'conv1';
    end

    function onResetSample(~, ~)
        if isBusy(), return; end
        spawnSample();
        setStatus('[SAMPLE SPAWN] Da cap phoi mau moi tai dau Bang tai 1.', 'ok');
        updateAll();
    end

    function onResetRack(~, ~)
        if isBusy(), return; end
        S.rackSlots(:) = false;
        setStatus('[LAB RACK] Da thay khay moi (0/6) - IN#6 "Khay trong" = ON.', 'ok');
        updateAll();
    end

    function v = getInputRaw(n)
        switch n
            case 1, v = strcmp(S.sampleState, 'conv1') && abs(S.samplePos(2) - S.conv1StopY) < 0.0005;   % phoi da ti vao chan
            case 2, v = S.out(1) && strcmp(S.sampleState, 'r1_grip');
            case 3, v = S.out(2) && strcmp(S.sampleState, 'r2_grip');
            case 4, v = strcmp(S.sampleState, 'rotary');
            case 5, v = strcmp(S.sampleState, 'conv2') && abs(S.samplePos(1) - S.conv2StopX) < 0.0005;
            case 6, v = ~any(S.rackSlots);
            case 7, v = S.doorClosed;
            case 8, v = S.analyzerReady;
            otherwise, v = false;
        end
    end

    function v = getInput(n)
        if n < 1 || n > 8
            v = false;
        elseif n == 1 && S.fault.in1Stuck
            v = false;      % Loi gia lap (bai thi nghiem 4): cam bien IN#1 hong, luon OFF
        elseif ~isnan(S.inForce(n))
            v = S.inForce(n) > 0;
        else
            v = getInputRaw(n);
        end
    end

    function forceInput(n, v)
        if n < 1 || n > 8, return; end
        if isempty(v) || (isnumeric(v) && isnan(v))
            S.inForce(n) = NaN;
        else
            S.inForce(n) = double(logical(v));
        end
        updateAll();
    end

    function onCycleForceInput(n)
        if isnan(S.inForce(n))
            S.inForce(n) = 1;  msg = 'FORCE ON';
        elseif S.inForce(n) > 0
            S.inForce(n) = 0;  msg = 'FORCE OFF';
        else
            S.inForce(n) = NaN; msg = 'tu dong (cam bien)';
        end
        setStatus(sprintf('[FORCE] IN#(%d) -> %s', n, msg), 'warn');
        updateAll();
    end

    function onToggleDoor(~, ~)
        S.doorClosed = ~S.doorClosed;
        if S.doorClosed
            setStatus('[SAFETY] Cua an toan DA DONG (IN#7 = ON).', 'ok');
        else
            setStatus('[SAFETY] Cua an toan MO (IN#7 = OFF) - khong the chay PLAY!', 'warn');
        end
        updateAll();
    end

    function onToggleAnalyzer(~, ~)
        S.analyzerReady = ~S.analyzerReady;
        setStatus(sprintf('[ANALYZER] May phan tich san sang (IN#8) = %s', onOff(S.analyzerReady)), 'ok');
        updateAll();
    end

    function onWorldTick(~, ~)
        try
            if isempty(fig) || ~isvalid(fig), return; end
            if S.running || S.busy
                % Khi robot chay, the gioi duoc buoc theo dong ho mo phong trong vong lap
                S.lastWorldTic = tic;
                return;
            end
            dt = min(toc(S.lastWorldTic), 0.5);
            S.lastWorldTic = tic;
            if stepWorld(dt)
                updateAll();
            end
        catch
        end
    end

    function moved = stepWorld(dt)
        % Bang tai chay voi van toc S.convSpeed (m/s) trong khoang thoi gian dt (s)
        moved = false;
        if S.eStop, return; end
        if S.out(3) && strcmp(S.sampleState, 'conv1') && S.samplePos(2) < S.conv1StopY
            S.samplePos(2) = min(S.samplePos(2) + S.convSpeed * dt, S.conv1StopY);
            moved = true;
        end
        if S.out(4) && strcmp(S.sampleState, 'conv2') && S.samplePos(1) < S.conv2StopX
            S.samplePos(1) = min(S.samplePos(1) + S.convSpeed * dt, S.conv2StopX);
            moved = true;
        end
    end

    % =====================================================================
    % HOME / SETUP (TOOL, USER FRAME, AN TOAN, RESET)
    % =====================================================================
    function onGoHome(~, ~)
        if ~canJog(), return; end
        rIdx = S.activeRobot;
        res = runTeachMove(rIdx, S.homeDeg(rIdx, :), 'MOVJ', 50);
        if strcmp(res, 'next')
            setStatus(sprintf('[HOME] R%d da ve vi tri Home.', rIdx), 'ok');
        end
    end

    function onHomeAll(~, ~)
        if ~canJog(), return; end
        for r = 1:2
            res = runTeachMove(r, S.homeDeg(r, :), 'MOVJ', 50);
            if ~strcmp(res, 'next'), return; end
        end
        setStatus('[HOME] Ca 2 robot da ve Home.', 'ok');
    end

    function onSetHome(~, ~)
        if ~canJog(), return; end
        rIdx = S.activeRobot;
        S.homeDeg(rIdx, :) = S.qDeg(rIdx, :);
        setStatus(sprintf('[HOME] Da luu Home R%d = %s', rIdx, sprintf('%.1f ', S.homeDeg(rIdx, :))), 'ok');
    end

    function onApplyTool(~, ~)
        if isBusy(), return; end
        vals = arrayfun(@(h) str2double(h.String), UI.edtTool);
        if any(isnan(vals))
            setStatus('[TOOL] Gia tri TCP khong hop le!', 'warn', false);
            return;
        end
        S.toolOffsetMM = vals;
        refreshJobList();
        setStatus(sprintf('[TOOL#0] TCP = (%.1f, %.1f, %.1f) mm so voi tool0.', vals), 'ok');
        updateAll();
    end

    function onDefaultTool(~, ~)
        def = [0 0 50];
        for k = 1:3
            UI.edtTool(k).String = sprintf('%.1f', def(k));
        end
        onApplyTool([], []);
    end

    function onApplyUserFrame(~, ~)
        if isBusy(), return; end
        vals = arrayfun(@(h) str2double(h.String), UI.edtUF);
        if any(isnan(vals))
            setStatus('[USER#1] Gia tri khong hop le!', 'warn', false);
            return;
        end
        S.userFrameDef = vals;
        applyUserFrameT(userFrameFromDef(vals));
        setStatus(sprintf('[USER#1] Goc (%.1f, %.1f, %.1f) mm, Rz = %.1f deg.', vals), 'ok');
    end

    function applyUserFrameT(T)
        S.T_world_user1 = T;
        set(G.hUserFrame, 'Matrix', T);
        refreshJobList();
        updateAll();
    end

    function onTeachUFPoint(k)
        if ~canJog(), return; end
        [~, T_tcp] = fkR(S.activeRobot, S.qDeg(S.activeRobot, :));
        S.ufTeachPts(k, :) = T_tcp(1:3, 4)' * 1000;
        names = {'ORG', 'XX', 'XY'};
        parts = cell(1, 3);
        for m = 1:3
            if any(isnan(S.ufTeachPts(m, :)))
                parts{m} = sprintf('%s: ---', names{m});
            else
                parts{m} = sprintf('%s:(%.0f,%.0f,%.0f)', names{m}, S.ufTeachPts(m, :));
            end
        end
        UI.lblUFPts.String = strjoin(parts, '  ');
        setStatus(sprintf('[USER FRAME] Da day diem %s.', names{k}), 'ok');
    end

    function onCalcUserFrame(~, ~)
        P = S.ufTeachPts;
        if any(isnan(P(:)))
            setStatus('[USER FRAME] Can day du 3 diem ORG, XX, XY.', 'warn', false);
            return;
        end
        xv = P(2, :) - P(1, :);
        yv = P(3, :) - P(1, :);
        zv = cross(xv, yv);
        if norm(xv) < 5 || norm(zv) < 1e-3 * norm(xv) * max(norm(yv), 1)
            setStatus('[USER FRAME] 3 diem trung nhau hoac thang hang - day lai!', 'warn');
            return;
        end
        xv = xv / norm(xv);
        zv = zv / norm(zv);
        yv = cross(zv, xv);
        T = eye(4);
        T(1:3, 1:3) = [xv', yv', zv'];
        T(1:3, 4) = P(1, :)' / 1000;
        yawDeg = atan2d(xv(2), xv(1));
        S.userFrameDef = [P(1, :), yawDeg];
        for m = 1:4
            UI.edtUF(m).String = sprintf('%.1f', S.userFrameDef(m));
        end
        applyUserFrameT(T);
        setStatus(sprintf('[USER#1] Da tinh tu 3 diem: goc (%.0f, %.0f, %.0f) mm, Rz ~ %.1f deg.', ...
            P(1, :), yawDeg), 'ok');
    end

    function onToggleSafety(~, ~)
        S.zoneEnable = logical(UI.chkZone2.Value);
        S.collEnable = logical(UI.chkColl.Value);
        S.envCollEnable = logical(UI.chkEnv.Value);
        setStatus(sprintf('[SAFETY] Vung giao thoa: %s | Va cham R1-R2: %s | Va cham moi truong: %s', ...
            onOff(S.zoneEnable), onOff(S.collEnable), onOff(S.envCollEnable)), 'ok');
        updateAll();
    end

    function onResetCell(~, ~)
        if isBusy()
            setStatus('[RESET CELL] Nhan HOLD truoc.', 'warn', false);
            return;
        end
        resetCellState();
        setStatus('[RESET CELL] Robot ve Home, xoa I/O, bien, phoi va khay.', 'ok');
        logEvent('Reset toan bo cell.');
        updateAll();
    end

    function resetCellState()
        S.qDeg = S.homeDeg;
        S.rotaryAngleDeg = 0;
        S.out(:) = false;
        S.inForce(:) = NaN;
        S.regI(:) = 0; S.regB(:) = 0; S.regR(:) = 0;
        S.rackSlots(:) = false;
        spawnSample();
        S.alarm = '';
        hideHitBox();
        S.shiftOn = false;
        S.cycleCount = 0;
        S.cycleSimStart = [];
        S.ctx = [];
        S.stack = {};
        S.trail = {zeros(0, 3), zeros(0, 3)};
        refreshRegList(true);
    end

    % =====================================================================
    % JOB EDITOR INFORM III (DANH SACH DONG + CON TRO)
    % =====================================================================
    function refreshJobList()
        S.prog = compileJob(S.jobLines);
        if ~isempty(S.prog.name)
            S.jobName = S.prog.name;
        end
        S.posVarsP = containers.Map('KeyType', 'char', 'ValueType', 'any');
        kP = keys(S.prog.posP);
        for k = 1:numel(kP)
            S.posVarsP(kP{k}) = S.prog.posP(kP{k});
        end
        n = numel(S.prog.lines);
        if n == 0
            items = {'(Job trong - hay them NOP va END)'};
        else
            items = cell(n, 1);
            for k = 1:n
                items{k} = sprintf('%04d  %s', k - 1, S.prog.lines{k});
            end
        end
        S.cursor = min(max(S.cursor, 1), max(n, 1));
        UI.lstJob.String = items;
        UI.lstJob.Value = S.cursor;
        UI.lblJobName.String = ['JOB: ', S.jobName];
        if S.textMode
            UI.edtText.String = S.jobLines;
        end
        S.ctx = [];
        S.stack = {};
        S.cycleSimStart = [];
        computePathPreview();
        updatePathGraphics();
        refreshVarList();
        updateLineEditFromCursor();
    end

    function setJobLines(lines, resetUndo)
        S.jobLines = cellstr(lines);
        S.jobLines = S.jobLines(:);
        if resetUndo
            S.undo = {};
        end
        S.cursor = 1;
        refreshJobList();
    end

    function syncFromText()
        if ~S.textMode, return; end
        newLines = cellstr(UI.edtText.String);
        newLines = newLines(:);
        if ~isequal(newLines, S.jobLines)
            pushUndo();
            S.jobLines = newLines;
            refreshJobList();
        end
    end

    function pushUndo()
        S.undo{end+1} = S.jobLines;
        if numel(S.undo) > 40
            S.undo(1) = [];
        end
    end

    function onUndo(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        if isempty(S.undo)
            setStatus('[UNDO] Khong con thao tac de hoan tac.', 'warn', false);
            return;
        end
        S.jobLines = S.undo{end};
        S.undo(end) = [];
        refreshJobList();
        setStatus(sprintf('[UNDO] Da hoan tac (con %d buoc).', numel(S.undo)), 'ok');
    end

    function setCursor(i)
        if S.running, return; end
        n = numel(S.prog.lines);
        S.cursor = min(max(round(i), 1), max(n, 1));
        UI.lstJob.Value = S.cursor;
        S.ctx = [];
        S.stack = {};
        S.cycleSimStart = [];
        updateLineEditFromCursor();
        updateExecLabel('CURSOR');
    end

    function onListSelect(src, ~)
        if S.running
            src.Value = S.cursor;
            return;
        end
        setCursor(src.Value);
    end

    function updateLineEditFromCursor()
        % Chi tu dien dong tai con tro neu nguoi dung chua go / chon mau lenh rieng
        if ~isempty(S.prog.lines) && S.cursor <= numel(S.prog.lines)
            cur = strtrim(char(UI.edtLine.String));
            if isempty(cur) || strcmp(cur, S.lineEditAuto)
                UI.edtLine.String = S.prog.lines{S.cursor};
                S.lineEditAuto = S.prog.lines{S.cursor};
            end
        end
        updateCursorMarker();
    end

    function showExecLine(pc)
        if pc >= 1 && pc <= numel(S.prog.lines)
            S.cursor = pc;
            UI.lstJob.Value = pc;
            if pc - UI.lstJob.ListboxTop > 14 || pc < UI.lstJob.ListboxTop
                UI.lstJob.ListboxTop = max(1, pc - 4);
            end
            updateCursorMarker();
        end
    end

    function updateExecLabel(tag)
        n = numel(S.prog.lines);
        if n == 0
            UI.lblExecLine.String = 'LINE [----]: (job trong)';
            return;
        end
        c = min(S.cursor, n);
        UI.lblExecLine.String = sprintf('%s [%04d/%04d]: %s', tag, c - 1, n - 1, S.prog.lines{c});
    end

    function onTemplate(src, ~)
        items = src.String;
        if src.Value <= 1, return; end
        UI.edtLine.String = strtrim(items{src.Value});
        src.Value = 1;
    end

    function onInsertLine(~, ~)
        txt = strtrim(UI.edtLine.String);
        if isempty(txt)
            setStatus('[EDIT] Nhap lenh vao o soan lenh truoc (hoac chon mau lenh).', 'warn', false);
            return;
        end
        err = validateInstr(upper(txt));
        if insertInstrLines({txt})
            S.lineEditAuto = txt;
            if isempty(err)
                setStatus(['[EDIT] Da chen: ', txt], 'ok');
            else
                setStatus(['[EDIT] Da chen (CANH BAO: ', err, '): ', txt], 'warn', false);
            end
        end
    end

    function onModifyLine(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        txt = strtrim(UI.edtLine.String);
        n = numel(S.prog.lines);
        if n == 0 || isempty(txt), return; end
        old = S.prog.lines{S.cursor};
        if any(strcmpi(old, {'NOP', 'END'}))
            setStatus('[EDIT] Khong sua dong NOP / END.', 'warn', false);
            return;
        end
        pushUndo();
        c = S.cursor;
        S.jobLines{S.prog.rawIdx(c)} = txt;
        S.lineEditAuto = txt;
        refreshJobList();
        setCursor(c);
        err = validateInstr(upper(txt));
        if isempty(err)
            setStatus(sprintf('[EDIT] Dong %04d: %s', c - 1, txt), 'ok');
        else
            setStatus(sprintf('[EDIT] Dong %04d (CANH BAO: %s)', c - 1, err), 'warn', false);
        end
    end

    function onDeleteLine(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        n = numel(S.prog.lines);
        if n == 0, return; end
        c = S.cursor;
        if any(strcmpi(S.prog.lines{c}, {'NOP', 'END'}))
            setStatus('[EDIT] Khong xoa duoc dong NOP / END.', 'warn', false);
            return;
        end
        pushUndo();
        removed = S.prog.lines{c};
        S.jobLines(S.prog.rawIdx(c)) = [];
        refreshJobList();
        setCursor(min(c, numel(S.prog.lines)));
        setStatus(['[EDIT] Da xoa: ', removed], 'ok');
    end

    function onMoveLine(dirSign)
        if ~canEdit(), return; end
        syncFromText();
        n = numel(S.prog.lines);
        c = S.cursor;
        c2 = c + dirSign;
        if n == 0 || c2 < 1 || c2 > n, return; end
        if any(strcmpi(S.prog.lines{c}, {'NOP', 'END'})) || any(strcmpi(S.prog.lines{c2}, {'NOP', 'END'}))
            setStatus('[EDIT] Khong di chuyen qua dong NOP / END.', 'warn', false);
            return;
        end
        pushUndo();
        a = S.prog.rawIdx(c);
        b = S.prog.rawIdx(c2);
        tmp = S.jobLines{a};
        S.jobLines{a} = S.jobLines{b};
        S.jobLines{b} = tmp;
        refreshJobList();
        setCursor(c2);
    end

    function ok = insertInstrLines(newLines)
        ok = false;
        if ~canEdit(), return; end
        syncFromText();
        pushUndo();
        doInsertLines(newLines);
        ok = true;
    end

    function doInsertLines(newLines)
        pos = getInsertPos();
        S.jobLines = [S.jobLines(1:pos-1); newLines(:); S.jobLines(pos:end)];
        lastRaw = pos + numel(newLines) - 1;
        refreshJobList();
        k = find(S.prog.rawIdx == lastRaw, 1);
        if ~isempty(k)
            setCursor(k);
        end
    end

    function pos = getInsertPos()
        n = numel(S.prog.lines);
        if n == 0
            pos = numel(S.jobLines) + 1;
            return;
        end
        c = min(max(S.cursor, 1), n);
        if strcmpi(S.prog.lines{c}, 'END')
            pos = S.prog.rawIdx(c);
        else
            pos = S.prog.rawIdx(c) + 1;
        end
    end

    function insertPosDeclRaw(declLine)
        instIdx = find(strcmpi(strtrim(S.jobLines), '//INST'), 1);
        if isempty(instIdx)
            if ~isempty(S.prog.rawIdx)
                instIdx = S.prog.rawIdx(1);
            else
                instIdx = numel(S.jobLines) + 1;
            end
        end
        S.jobLines = [S.jobLines(1:instIdx-1); {declLine}; S.jobLines(instIdx:end)];
        S.prog = compileJob(S.jobLines);
    end

    function name = nextVarName(prefix)
        if prefix == 'C'
            ks = keys(S.prog.posC);
            fmt = 'C%05d';
        else
            ks = keys(S.prog.posP);
            fmt = 'P%03d';
        end
        mx = -1;
        for k = 1:numel(ks)
            mx = max(mx, str2double(ks{k}(2:end)));
        end
        name = sprintf(fmt, mx + 1);
    end

    function [rob, frame] = contextAt(idx)
        rob = 1;
        frame = 'WORLD';
        for k = 1:min(idx, numel(S.prog.lines))
            u = upper(S.prog.lines{k});
            t = regexp(u, '^(?:SETROBOT|ROBOT)\s+([12])\s*$', 'tokens', 'once');
            if ~isempty(t)
                rob = str2double(t{1});
            elseif startsWith(u, 'UF#(1)') || startsWith(u, 'FRAME USER')
                frame = 'USER1';
            elseif startsWith(u, 'UF#(0)') || startsWith(u, 'FRAME WORLD') || startsWith(u, 'FRAME BASE')
                frame = 'WORLD';
            end
        end
    end

    function pv = currentPoseP(rIdx, frame)
        [~, T] = fkR(rIdx, S.qDeg(rIdx, :));
        if strcmp(frame, 'USER1')
            T = inv_tform(S.T_world_user1) * T;
        end
        pv = [T(1:3, 4)' * 1000, rad2deg(rotm2rpy_local(T(1:3, 1:3)))];
    end

    function onTeachMove(type)
        if ~canEdit(), return; end
        syncFromText();
        rIdx = S.activeRobot;
        vj = str2double(UI.edtVJ.String);
        if isnan(vj) || vj <= 0, vj = 50; end
        vj = min(vj, 100);
        v = str2double(UI.edtV.String);
        if isnan(v) || v <= 0, v = 150; end
        plStr = '';
        if UI.popPL.Value > 1
            plStr = [' PL=', UI.popPL.String{UI.popPL.Value}];
        end
        [robCtx, frameCtx] = contextAt(S.cursor);
        pushUndo();
        if strcmp(type, 'MOVLP')
            name = nextVarName('P');
            decl = sprintf('%s=%s', name, formatVals(currentPoseP(rIdx, frameCtx), '%.2f'));
            instr = sprintf('MOVL %s V=%.1f%s', name, v, plStr);
        else
            name = nextVarName('C');
            decl = sprintf('%s=%s', name, formatVals(S.qDeg(rIdx, :), '%.2f'));
            switch type
                case 'MOVJ', instr = sprintf('MOVJ %s VJ=%.2f%s', name, vj, plStr);
                case 'MOVL', instr = sprintf('MOVL %s V=%.1f%s', name, v, plStr);
                otherwise,   instr = sprintf('MOVC %s V=%.1f%s', name, v, plStr);
            end
        end
        insertPosDeclRaw(decl);
        newL = {instr};
        if robCtx ~= rIdx
            newL = [{sprintf('SETROBOT %d', rIdx)}; newL];
        end
        doInsertLines(newL);
        setStatus(sprintf('[TEACH] R%d: %s  (%s)', rIdx, instr, decl), 'ok');
    end

    function onModifyPos(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        if isempty(S.prog.lines), return; end
        c = S.cursor;
        lin = S.prog.lines{c};
        u = upper(lin);
        if isempty(regexp(u, '^(MOVJ|MOVL|MOVC)\s', 'once')) || contains(u, 'EXTA')
            setStatus('[MODIFY] Dua con tro toi lenh MOVJ / MOVL / MOVC can sua diem.', 'warn', false);
            return;
        end
        [robCtx, frameCtx] = contextAt(c);
        rIdx = S.activeRobot;
        if robCtx ~= rIdx
            setStatus(sprintf('[MODIFY] Dong nay thuoc R%d - hay chon ROBOT %d.', robCtx, robCtx), 'warn', false);
            return;
        end
        frameUse = frameCtx;
        if contains(u, 'UF#(1)'), frameUse = 'USER1'; end
        tokC = regexp(u, '\<(C\d+)\>', 'tokens', 'once');
        tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
        pushUndo();
        if ~isempty(tokC) && isKey(S.prog.posRaw, tokC{1})
            S.jobLines{S.prog.posRaw(tokC{1})} = sprintf('%s=%s', tokC{1}, formatVals(S.qDeg(rIdx, :), '%.2f'));
            what = tokC{1};
        elseif ~isempty(tokP) && isKey(S.prog.posRaw, tokP{1})
            S.jobLines{S.prog.posRaw(tokP{1})} = sprintf('%s=%s', tokP{1}, formatVals(currentPoseP(rIdx, frameUse), '%.2f'));
            what = tokP{1};
        elseif ~isempty(regexp(u, '\<[XYZ]\s*=', 'once'))
            pv = currentPoseP(rIdx, frameUse);
            keysXYZ = {'X', 'Y', 'Z', 'RX', 'RY', 'RZ'};
            newLine = lin;
            for k = 1:6
                newLine = setNumParam(newLine, keysXYZ{k}, pv(k));
            end
            S.jobLines{S.prog.rawIdx(c)} = newLine;
            what = 'X/Y/Z';
        elseif ~isempty(regexp(u, '\<J1\s*=', 'once'))
            newLine = lin;
            for k = 1:6
                newLine = setNumParam(newLine, sprintf('J%d', k), S.qDeg(rIdx, k));
            end
            S.jobLines{S.prog.rawIdx(c)} = newLine;
            what = 'J1..J6';
        else
            name = nextVarName('C');
            rawLine = S.prog.rawIdx(c);
            newLine = regexprep(lin, '^(\S+)', ['$1 ', name], 'once');
            S.jobLines{rawLine} = newLine;
            insertPosDeclRaw(sprintf('%s=%s', name, formatVals(S.qDeg(rIdx, :), '%.2f')));
            what = name;
        end
        refreshJobList();
        setCursor(c);
        setStatus(sprintf('[MODIFY POS] Dong %04d: da ghi de %s bang tu the hien tai cua R%d.', c - 1, what, rIdx), 'ok');
    end

    function onToggleTextMode(~, ~)
        if isBusy(), return; end
        if ~S.textMode
            S.textMode = true;
            UI.edtText.String = S.jobLines;
            UI.edtText.Visible = 'on';
            UI.lstJob.Visible = 'off';
            UI.btnTextMode.String = 'XONG -> DANH SACH';
            UI.btnTextMode.BackgroundColor = [0.70 0.45 0.15];
            setStatus('[TEXT MODE] Sua truc tiep toan bo file .JBI, nhan XONG de bien dich lai.', 'ok');
        else
            syncFromText();
            S.textMode = false;
            UI.edtText.Visible = 'off';
            UI.lstJob.Visible = 'on';
            UI.btnTextMode.String = 'CHE DO TEXT';
            UI.btnTextMode.BackgroundColor = [0.40 0.32 0.50];
            refreshJobList();
            setStatus(sprintf('[TEXT MODE] Da bien dich: %d dong lenh, %d bien C, %d bien P.', ...
                numel(S.prog.lines), S.prog.posC.Count, S.prog.posP.Count), 'ok');
        end
    end

    function onNewJob(~, ~)
        if ~canEdit(), return; end
        answer = inputdlg('Ten JOB moi (A-Z, 0-9, _):', 'NEW JOB', 1, {'NEW_JOB'});
        if isempty(answer) || isempty(strtrim(answer{1})), return; end
        name = upper(regexprep(strtrim(answer{1}), '[^\w]', '_'));
        syncFromText();
        pushUndo();
        lines = {'/JOB'; ['//NAME ', name]; '//POS'; '//INST'; ...
            ['///DATE ', char(datetime('now', 'Format', 'yyyy/MM/dd HH:mm'))]; 'NOP'; 'END'};
        S.jobFile = fullfile(S.jobDir, [name, '.JBI']);
        S.jobName = name;
        setJobLines(lines, false);
        setStatus(['[NEW JOB] Da tao job moi: ', name], 'ok');
    end

    function onLoadJBIFile(~, ~)
        if ~canEdit(), return; end
        [fName, fPath] = uigetfile({'*.JBI;*.jbi;*.txt', 'Yaskawa INFORM Job (*.JBI)'}, ...
            'Mo file Yaskawa INFORM (.JBI)', S.jobDir);
        if isequal(fName, 0), return; end
        lines = readLinesFromFile(fullfile(fPath, fName));
        if isempty(lines)
            setStatus('[ERROR] Khong doc duoc file .JBI (hoac file rong)!', 'err');
            return;
        end
        syncFromText();
        pushUndo();
        S.jobDir = fPath;
        S.jobFile = fullfile(fPath, fName);
        [~, base] = fileparts(fName);
        S.jobName = upper(base);
        setJobLines(lines, false);
        setStatus(sprintf('[LOADED .JBI] %s - %d dong lenh.', fName, numel(S.prog.lines)), 'ok');
        logEvent(['Nap job: ', S.jobFile]);
    end

    function onSaveJBIFile(~, ~)
        syncFromText();
        [fName, fPath] = uiputfile({'*.JBI;*.jbi', 'Yaskawa INFORM Job (*.JBI)'}, ...
            'Luu file Yaskawa INFORM (.JBI)', fullfile(S.jobDir, [S.jobName, '.JBI']));
        if isequal(fName, 0), return; end
        [~, base] = fileparts(fName);
        nameIdx = find(startsWith(upper(strtrim(S.jobLines)), '//NAME'), 1);
        if ~isempty(nameIdx)
            S.jobLines{nameIdx} = ['//NAME ', upper(base)];
        end
        writeLinesToFile(fullfile(fPath, fName), S.jobLines);
        S.jobDir = fPath;
        S.jobFile = fullfile(fPath, fName);
        refreshJobList();
        setStatus(['[SAVED .JBI] Da luu: ', S.jobFile], 'ok');
        logEvent(['Luu job: ', S.jobFile]);
    end

    function onLoadDefaultInform(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        pushUndo();
        S.jobFile = jbiFileDefault;
        S.jobName = 'LAB_WORKCELL_AUTO';
        setJobLines(getDefaultInformProgram(), false);
        setStatus('[INFORM] Da nap chuong trinh mau Phong Thi Nghiem (co the UNDO).', 'ok');
    end

    function onCheckJob(~, ~)
        syncFromText();
        errs = {};
        L = S.prog.lines;
        if isempty(L) || ~strcmpi(L{1}, 'NOP')
            errs{end+1} = 'Dong 0000 phai la NOP';
        end
        if isempty(L) || ~strcmpi(L{end}, 'END')
            errs{end+1} = 'Dong cuoi phai la END';
        end
        for k = 1:numel(L)
            u = upper(L{k});
            e = validateInstr(u);
            if isempty(e)
                e = checkReferences(u);
            end
            if ~isempty(e)
                errs{end+1} = sprintf('Dong %04d: %s  ->  %s', k - 1, L{k}, e); %#ok<AGROW>
            end
        end
        if isempty(errs)
            setStatus(sprintf('[CHECK OK] Job %s: %d dong, %d bien C, %d bien P - khong co loi.', ...
                S.jobName, numel(L), S.prog.posC.Count, S.prog.posP.Count), 'ok');
        else
            for k = numel(errs):-1:1
                logEvent(['CHECK: ', errs{k}]);
            end
            setStatus(sprintf('[CHECK] Phat hien %d loi - xem tab ALARM / LOG. Loi dau: %s', numel(errs), errs{1}), 'err', false);
        end
    end

    function e = checkReferences(u)
        e = '';
        tokC = regexp(u, '\<(C\d+)\>', 'tokens', 'once');
        if ~isempty(tokC) && ~isKey(S.prog.posC, tokC{1})
            e = ['Bien vi tri chua khai bao: ', tokC{1}];
            return;
        end
        if ~isempty(regexp(u, '^(MOVJ|MOVL|MOVC|IMOV|SFTON)\s', 'once'))
            tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
            if ~isempty(tokP) && ~isKey(S.posVarsP, tokP{1})
                e = ['Bien vi tri chua khai bao: ', tokP{1}];
                return;
            end
        end
        tokJ = regexp(u, '^JUMP\s+(\*\w+)', 'tokens', 'once');
        if ~isempty(tokJ) && ~isKey(S.prog.labels, tokJ{1})
            e = ['Khong tim thay nhan ', tokJ{1}];
            return;
        end
        tokCall = regexp(u, '^CALL\s+JOB:(\w+)', 'tokens', 'once');
        if ~isempty(tokCall) && isempty(loadSubJobLines(tokCall{1}))
            e = ['Khong tim thay job con ', tokCall{1}, '.JBI'];
        end
    end

    % =====================================================================
    % DUONG DAY DIEM (PATH PREVIEW) TREN KHONG GIAN 3D
    % =====================================================================
    function computePathPreview()
        n = numel(S.prog.lines);
        S.pathPts = nan(n, 3);
        S.pathRob = zeros(n, 1);
        rob = 1;
        frame = 'WORLD';
        shiftOn = false;
        shiftVec = [0; 0; 0];
        lastT = cell(1, 2);
        for r = 1:2
            [~, lastT{r}] = fkR(r, S.qDeg(r, :));
        end
        for k = 1:n
            u = upper(S.prog.lines{k});
            t = regexp(u, '^(?:SETROBOT|ROBOT)\s+([12])\s*$', 'tokens', 'once');
            if ~isempty(t)
                rob = str2double(t{1});
                continue;
            end
            if startsWith(u, 'UF#(1)') || startsWith(u, 'FRAME USER'), frame = 'USER1'; continue; end
            if startsWith(u, 'UF#(0)') || startsWith(u, 'FRAME WORLD') || startsWith(u, 'FRAME BASE'), frame = 'WORLD'; continue; end
            if startsWith(u, 'SFTOFF'), shiftOn = false; continue; end
            if startsWith(u, 'SFTON')
                [shiftVec, okS] = getShiftVector(u, S.prog);
                shiftOn = okS;
                continue;
            end
            if isempty(regexp(u, '^(MOVJ|MOVL|MOVC|IMOV)\s', 'once')) || contains(u, 'EXTA')
                continue;
            end
            try
                if startsWith(u, 'IMOV')
                    T = imovTarget(u, frame, lastT{rob}, S.prog);
                else
                    [kind, val] = parseMotionTarget(u, rob, frame, S.prog);
                    switch kind
                        case 'joint'
                            [~, T] = fkR(rob, val);
                        case 'pose'
                            T = val;
                        otherwise
                            continue;
                    end
                    if shiftOn
                        T(1:3, 4) = T(1:3, 4) + shiftVec;
                    end
                end
                S.pathPts(k, :) = T(1:3, 4)';
                S.pathRob(k) = rob;
                lastT{rob} = T;
            catch
            end
        end
    end

    function updatePathGraphics()
        if ~isfield(G, 'hPathR1'), return; end
        hP = [G.hPathR1, G.hPathR2];
        for r = 1:2
            idx = (S.pathRob == r) & ~isnan(S.pathPts(:, 1));
            if S.showPath && any(idx)
                set(hP(r), 'XData', S.pathPts(idx, 1), 'YData', S.pathPts(idx, 2), 'ZData', S.pathPts(idx, 3));
            else
                set(hP(r), 'XData', nan, 'YData', nan, 'ZData', nan);
            end
        end
        updateCursorMarker();
    end

    function updateCursorMarker()
        if ~isfield(G, 'hCursorPt'), return; end
        c = S.cursor;
        if S.showPath && c >= 1 && c <= size(S.pathPts, 1) && ~isnan(S.pathPts(c, 1))
            set(G.hCursorPt, 'XData', S.pathPts(c, 1), 'YData', S.pathPts(c, 2), 'ZData', S.pathPts(c, 3));
        else
            set(G.hCursorPt, 'XData', nan, 'YData', nan, 'ZData', nan);
        end
    end

    % =====================================================================
    % TAB BIEN: BIEN VI TRI C/P & THANH GHI I/B/R
    % =====================================================================
    function refreshVarList()
        kC = sort(keys(S.prog.posC));
        kP = sort(keys(S.prog.posP));
        items = {};
        S.varKeys = {};
        for k = 1:numel(kC)
            items{end+1} = sprintf('%-7s J:%s', kC{k}, sprintf('%7.1f', S.prog.posC(kC{k}))); %#ok<AGROW>
            S.varKeys{end+1} = kC{k};
        end
        for k = 1:numel(kP)
            items{end+1} = sprintf('%-7s P:%s', kP{k}, sprintf('%7.1f', S.prog.posP(kP{k}))); %#ok<AGROW>
            S.varKeys{end+1} = kP{k};
        end
        if isempty(items)
            items = {'(Job chua co bien vi tri)'};
        end
        UI.lstVars.String = items;
        UI.lstVars.Value = min(max(UI.lstVars.Value, 1), numel(items));
    end

    function [name, val] = selectedVar()
        name = '';
        val = [];
        k = UI.lstVars.Value;
        if k < 1 || k > numel(S.varKeys), return; end
        name = S.varKeys{k};
        if name(1) == 'C'
            val = S.prog.posC(name);
        else
            val = S.prog.posP(name);
        end
    end

    function onVarSelect(~, ~)
        [name, val] = selectedVar();
        if isempty(name), return; end
        UI.edtVarVal.String = formatVals(val, '%.2f');
    end

    function onGoToVar(mtype)
        if ~canJog(), return; end
        [name, val] = selectedVar();
        if isempty(name)
            setStatus('[BIEN] Chon mot bien vi tri trong danh sach.', 'warn', false);
            return;
        end
        rIdx = S.activeRobot;
        if name(1) == 'C'
            qGoal = val;
        else
            [qGoal, ok] = ikR(rIdx, poseFromVals(val, false), S.qDeg(rIdx, :));
            if ~ok
                setStatus(sprintf('[BIEN] %s ngoai tam voi cua R%d!', name, rIdx), 'warn', false);
                return;
            end
        end
        if strcmp(mtype, 'MOVJ')
            res = runTeachMove(rIdx, qGoal, 'MOVJ', 50);
        else
            res = runTeachMove(rIdx, qGoal, 'MOVL', 150);
        end
        if strcmp(res, 'next')
            setStatus(sprintf('[GO TO] R%d da toi %s (%s).', rIdx, name, mtype), 'ok');
        end
    end

    function onOverwriteVar(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        [name, ~] = selectedVar();
        if isempty(name) || ~isKey(S.prog.posRaw, name), return; end
        rIdx = S.activeRobot;
        pushUndo();
        if name(1) == 'C'
            S.jobLines{S.prog.posRaw(name)} = sprintf('%s=%s', name, formatVals(S.qDeg(rIdx, :), '%.2f'));
        else
            S.jobLines{S.prog.posRaw(name)} = sprintf('%s=%s', name, formatVals(currentPoseP(rIdx, 'WORLD'), '%.2f'));
        end
        sel = UI.lstVars.Value;
        refreshJobList();
        UI.lstVars.Value = min(sel, numel(UI.lstVars.String));
        onVarSelect([], []);
        setStatus(sprintf('[BIEN] Da ghi de %s = tu the hien tai cua R%d.', name, rIdx), 'ok');
    end

    function onNewVar(prefix)
        if ~canEdit(), return; end
        syncFromText();
        rIdx = S.activeRobot;
        pushUndo();
        name = nextVarName(prefix);
        if prefix == 'C'
            decl = sprintf('%s=%s', name, formatVals(S.qDeg(rIdx, :), '%.2f'));
        else
            decl = sprintf('%s=%s', name, formatVals(currentPoseP(rIdx, 'WORLD'), '%.2f'));
        end
        insertPosDeclRaw(decl);
        refreshJobList();
        k = find(strcmp(S.varKeys, name), 1);
        if ~isempty(k)
            UI.lstVars.Value = k;
            onVarSelect([], []);
        end
        setStatus(['[BIEN] Da tao bien moi: ', decl], 'ok');
    end

    function onEditVarValue(~, ~)
        if ~canEdit(), return; end
        syncFromText();
        [name, ~] = selectedVar();
        if isempty(name) || ~isKey(S.prog.posRaw, name), return; end
        vals = sscanf(strrep(UI.edtVarVal.String, ',', ' '), '%f')';
        if (name(1) == 'C' && numel(vals) ~= 6) || (name(1) == 'P' && ~any(numel(vals) == [3 6]))
            setStatus('[BIEN] Can 6 gia tri (C) hoac 3/6 gia tri (P), cach nhau dau phay.', 'warn', false);
            return;
        end
        pushUndo();
        S.jobLines{S.prog.posRaw(name)} = sprintf('%s=%s', name, formatVals(vals, '%.2f'));
        sel = UI.lstVars.Value;
        refreshJobList();
        UI.lstVars.Value = min(sel, numel(UI.lstVars.String));
        setStatus(sprintf('[BIEN] %s = %s', name, formatVals(vals, '%.2f')), 'ok');
    end

    function refreshRegList(force)
        snap = [S.regI(1:10), S.regB(1:5), S.regR(1:5)];
        if ~force && isfield(S, 'regCache') && isequal(snap, S.regCache), return; end
        S.regCache = snap;
        items = cell(20, 1);
        for k = 1:10
            items{k} = sprintf('I%03d = %d', k - 1, S.regI(k));
        end
        for k = 1:5
            items{10 + k} = sprintf('B%03d = %d', k - 1, S.regB(k));
            items{15 + k} = sprintf('R%03d = %.3f', k - 1, S.regR(k));
        end
        UI.lstRegs.String = items;
    end

    function onRegSelect(src, ~)
        txt = src.String{src.Value};
        UI.edtReg.String = strrep(txt, ' ', '');
    end

    function onSetRegister(~, ~)
        tok = regexp(upper(strtrim(UI.edtReg.String)), '^([IBR]\d+)\s*=\s*(-?[\d\.]+)$', 'tokens', 'once');
        if isempty(tok)
            setStatus('[REG] Cu phap: I001=5 / B000=1 / R002=1.5', 'warn', false);
            return;
        end
        if ~setVar(tok{1}, str2double(tok{2}))
            setStatus('[REG] Chi so thanh ghi 000..099.', 'warn', false);
            return;
        end
        refreshRegList(true);
        setStatus(sprintf('[REG] %s = %s', tok{1}, tok{2}), 'ok');
        updateAll();
    end

    % =====================================================================
    % THUC THI CHUONG TRINH: START / HOLD / FWD / BWD
    % =====================================================================
    function onStart(~, ~)
        if isBusy(), return; end
        if ~strcmp(S.mode, 'PLAY')
            setStatus('[START] Chi START duoc trong che do PLAY (TEACH: dung FWD / BWD).', 'warn', false);
            return;
        end
        if ~checkReady(), return; end
        if ~getInput(7)
            raiseAlarm(1001, 'CUA AN TOAN MO (IN#7 = OFF) - khong the START');
            return;
        end
        syncFromText();
        if isempty(S.prog.lines)
            setStatus('[START] Job trong!', 'warn', false);
            return;
        end
        runProgram(strcmp(S.cycleMode, 'STEP'));
    end

    function onHold(~, ~)
        if isBusy()
            S.holdReq = true;
            setStatus('[HOLD] Dang dung robot...', 'warn');
        else
            setStatus('[HOLD] Robot dang dung.', 'ok');
        end
    end

    function onFwd(~, ~)
        if isBusy(), return; end
        if ~strcmp(S.mode, 'TEACH')
            setStatus('[FWD] FWD / BWD chi dung trong TEACH (PLAY: dung START).', 'warn', false);
            return;
        end
        if ~checkReady(), return; end
        syncFromText();
        if isempty(S.prog.lines), return; end
        runProgram(true);
    end

    function onBwd(~, ~)
        if isBusy(), return; end
        if ~strcmp(S.mode, 'TEACH')
            setStatus('[BWD] FWD / BWD chi dung trong TEACH.', 'warn', false);
            return;
        end
        if ~checkReady(), return; end
        syncFromText();
        kPrev = 0;
        for k = min(S.cursor, numel(S.prog.lines)) - 1:-1:1
            uk = upper(S.prog.lines{k});
            if ~isempty(regexp(uk, '^(MOVJ|MOVL|MOVC)\s', 'once')) && ~contains(uk, 'EXTA')
                kPrev = k;
                break;
            end
        end
        if kPrev == 0
            setStatus('[BWD] Khong con diem di chuyen nao phia truoc con tro.', 'warn', false);
            return;
        end
        [rob, frame] = contextAt(kPrev);
        S.activeRobot = rob;
        UI.popRobot.Value = rob;
        S.runFrame = frame;
        S.shiftOn = false;
        S.busy = true;
        S.holdReq = false;
        showExecLine(kPrev);
        updateExecLabel('BWD');
        u = regexprep(upper(S.prog.lines{kPrev}), '^MOVC', 'MOVL');
        res = execMotion(u, kPrev, S.prog, false);
        S.busy = false;
        S.ctx = [];
        S.stack = {};
        if strcmp(res, 'next')
            setStatus(sprintf('[BWD] R%d da lui ve diem dong %04d.', rob, kPrev - 1), 'ok');
        end
        updateAll();
    end

    function runProgram(singleStep)
        S.running = true;
        S.holdReq = false;
        freshStart = isempty(S.ctx);
        ensureContext();
        isPlay = strcmp(S.mode, 'PLAY');
        if freshStart || isempty(S.lastRun)
            S.lastRun = newRunRecord();
        end
        S.lastRun.mode = S.mode;
        S.lastRun.minOvr = min(S.lastRun.minOvr, S.ovrPct);
        if isPlay && isempty(S.cycleSimStart)
            S.cycleSimStart = S.simTime;
        end
        if isPlay && ~singleStep
            setStatus(sprintf('[PLAY] Dang chay JOB %s (%s, OVR %d%%)...', S.jobName, S.cycleMode, S.ovrPct), 'ok');
            logEvent(sprintf('START job %s tu dong %04d (%s)', S.jobName, S.ctx.pc - 1, S.cycleMode));
        end
        paceStart();
        stopReason = 'hold'; %#ok<NASGU>
        while true
            if isempty(fig) || ~isvalid(fig), return; end
            if ~motionOk()
                stopReason = 'hold';
                break;
            end
            [res, didWork] = execStep();
            if strcmp(res, 'end')
                if isPlay
                    S.cycleCount = S.cycleCount + 1;
                    if ~isempty(S.cycleSimStart)
                        S.lastCycleTime = S.simTime - S.cycleSimStart;
                    end
                    S.lastRun.cycleTimes(end+1) = S.lastCycleTime;
                    S.cycleSimStart = [];
                    logEvent(sprintf('Ket thuc chu ky #%d cua %s - %.2f s (mo phong)', S.cycleCount, S.jobName, S.lastCycleTime));
                    if strcmp(S.cycleMode, 'AUTO') && ~singleStep
                        S.ctx = struct('prog', S.prog, 'pc', 1, 'isMain', true);
                        S.stack = {};
                        S.cycleSimStart = S.simTime;
                        continue;
                    end
                end
                S.ctx = [];
                S.stack = {};
                showExecLine(1);
                stopReason = 'end';
                break;
            elseif any(strcmp(res, {'pause', 'alarm', 'hold'}))
                stopReason = res;
                break;
            end
            if didWork
                advanceInstr();
            end
            if singleStep && didWork
                stopReason = 'step';
                break;
            end
        end
        S.running = false;
        S.lastRun.endSim = S.simTime;
        S.lastRun.stopReason = stopReason;
        switch stopReason
            case 'end'
                if isPlay
                    setStatus(sprintf('[END] Hoan thanh JOB %s - chu ky #%d: %.2f s (mo phong).', ...
                        S.jobName, S.cycleCount, S.lastCycleTime), 'ok');
                else
                    setStatus('[END] Da toi END - con tro ve dong 0000.', 'ok');
                end
            case 'hold'
                if isempty(S.alarm) && ~S.eStop && S.servoOn
                    setStatus(sprintf('[HOLD] Tam dung tai dong %04d. Nhan START / FWD de chay tiep.', ...
                        S.cursor - 1), 'warn');
                end
            case 'step'
                updateExecLabel('STEP');
        end
        S.holdReq = false;
        updateLineEditFromCursor();
        updateAll();
    end

    function ensureContext()
        if ~isempty(S.ctx), return; end
        S.ctx = struct('prog', S.prog, 'pc', S.cursor, 'isMain', true);
        S.stack = {};
        [rob, frame, shiftOn, shiftVec] = runContextBefore(S.cursor);
        S.activeRobot = rob;
        UI.popRobot.Value = rob;
        S.runFrame = frame;
        S.shiftOn = shiftOn;
        S.shiftVec = shiftVec;
    end

    function [rob, frame, shiftOn, shiftVec] = runContextBefore(idx)
        [rob, frame] = contextAt(idx - 1);
        shiftOn = false;
        shiftVec = [0; 0; 0];
        for k = 1:min(idx - 1, numel(S.prog.lines))
            uk = upper(S.prog.lines{k});
            if startsWith(uk, 'SFTOFF')
                shiftOn = false;
            elseif startsWith(uk, 'SFTON')
                [shiftVec, shiftOn] = getShiftVector(uk, S.prog);
            end
        end
    end

    function ok = motionOk()
        ok = false;
        if isempty(fig) || ~isvalid(fig), return; end
        if S.holdReq || S.eStop || ~S.servoOn || ~isempty(S.alarm), return; end
        if S.running && strcmp(S.mode, 'PLAY') && ~getInput(7)
            raiseAlarm(1001, 'CUA AN TOAN MO TRONG KHI PLAY - robot dung');
            return;
        end
        ok = true;
    end

    function [res, didWork] = execStep()
        prog = S.ctx.prog;
        pc = S.ctx.pc;
        didWork = false;
        if pc < 1 || pc > numel(prog.lines)
            res = popOrEnd();
            return;
        end
        lin = prog.lines{pc};
        if S.ctx.isMain
            showExecLine(pc);
            UI.lblExecLine.String = sprintf('RUN [%04d/%04d]: %s', pc - 1, numel(prog.lines) - 1, lin);
        else
            UI.lblExecLine.String = sprintf('CALL JOB:%s [%04d]: %s', prog.name, pc - 1, lin);
        end
        [r, nextPc, didWork] = execInstr(lin, pc, prog);
        switch r
            case 'next'
                S.ctx.pc = nextPc;
                res = 'ok';
            case 'end'
                res = popOrEnd();
            case 'call'
                S.ctx.pc = nextPc;
                S.stack{end+1} = S.ctx;
                S.ctx = struct('prog', S.pendingCall, 'pc', 1, 'isMain', false);
                res = 'ok';
            case 'pause'
                S.ctx.pc = nextPc;
                res = 'pause';
            otherwise
                res = r;
        end
    end

    function res = popOrEnd()
        if isempty(S.stack)
            res = 'end';
        else
            S.ctx = S.stack{end};
            S.stack(end) = [];
            res = 'ok';
        end
    end

    % =====================================================================
    % BO THONG DICH 1 DONG LENH INFORM III
    % =====================================================================
    function [res, nextPc, didWork] = execInstr(lin, pc, prog)
        res = 'next';
        nextPc = pc + 1;
        didWork = true;
        u = upper(strtrim(lin));
        if isempty(u) || startsWith(u, '''') || startsWith(u, '//') || strcmp(u, 'NOP') || startsWith(u, '*')
            didWork = false;
            return;
        end
        if strcmp(u, 'END')
            res = 'end';
            return;
        end

        % --- Lenh dieu khien luong co the kem IF ---
        if ~isempty(regexp(u, '^(JUMP|CALL|RET|PAUSE)\>', 'once'))
            body = u;
            condOk = true;
            tokIf = regexp(u, '^(.*?)\s+IF\s+(.+)$', 'tokens', 'once');
            if ~isempty(tokIf)
                body = strtrim(tokIf{1});
                [condOk, valid] = evalCond(tokIf{2});
                if ~valid
                    raiseAlarm(2001, sprintf('Dieu kien IF sai cu phap (dong %04d): %s', pc - 1, tokIf{2}));
                    res = 'alarm';
                    return;
                end
            end
            if strcmp(body, 'RET')
                if condOk, res = 'end'; end
                return;
            end
            if strcmp(body, 'PAUSE')
                if condOk
                    res = 'pause';
                    setStatus(sprintf('[PAUSE] Dung tai dong %04d - nhan START / FWD de tiep tuc.', pc - 1), 'warn');
                end
                return;
            end
            tok = regexp(body, '^JUMP\s+(\*\w+)$', 'tokens', 'once');
            if ~isempty(tok)
                if condOk
                    if isKey(prog.labels, tok{1})
                        nextPc = prog.labels(tok{1});
                    else
                        raiseAlarm(2002, sprintf('Khong tim thay nhan %s (dong %04d)', tok{1}, pc - 1));
                        res = 'alarm';
                    end
                end
                return;
            end
            tok = regexp(body, '^CALL\s+JOB:(\w+)$', 'tokens', 'once');
            if ~isempty(tok)
                if condOk
                    if numel(S.stack) >= 8
                        raiseAlarm(5001, 'CALL JOB long nhau qua 8 cap');
                        res = 'alarm';
                        return;
                    end
                    subLines = loadSubJobLines(tok{1});
                    if isempty(subLines)
                        raiseAlarm(2004, sprintf('Khong tim thay JOB:%s (%s.JBI)', tok{1}, tok{1}));
                        res = 'alarm';
                        return;
                    end
                    sub = compileJob(subLines);
                    if isempty(sub.name), sub.name = tok{1}; end
                    kP = keys(sub.posP);
                    for k = 1:numel(kP)
                        S.posVarsP(kP{k}) = sub.posP(kP{k});
                    end
                    S.pendingCall = sub;
                    res = 'call';
                    setStatus(['[CALL] Goi job con JOB:', sub.name], 'ok');
                end
                return;
            end
            raiseAlarm(2001, sprintf('Lenh khong hop le (dong %04d): %s', pc - 1, lin));
            res = 'alarm';
            return;
        end

        % --- Chon robot / he toa do ---
        tok = regexp(u, '^(?:SETROBOT|ROBOT)\s+(\d+)$', 'tokens', 'once');
        if ~isempty(tok)
            r = str2double(tok{1});
            if r == 1 || r == 2
                S.activeRobot = r;
                UI.popRobot.Value = r;
                updateAll();
            else
                raiseAlarm(2001, sprintf('Robot R%d khong ton tai (dong %04d)', r, pc - 1));
                res = 'alarm';
            end
            return;
        end
        if startsWith(u, 'UF#(1)') || startsWith(u, 'FRAME USER')
            S.runFrame = 'USER1';
            S.coordMode = 'USER1';
            updateCoordButtons();
            updateAll();
            return;
        end
        if startsWith(u, 'UF#(0)') || startsWith(u, 'FRAME WORLD') || startsWith(u, 'FRAME BASE')
            S.runFrame = 'WORLD';
            S.coordMode = 'WORLD';
            updateCoordButtons();
            updateAll();
            return;
        end

        % --- Thoi gian / I/O ---
        tok = regexp(u, '^TIMER\s+T\s*=\s*([\d\.]+)$', 'tokens', 'once');
        if ~isempty(tok)
            if ~waitSeconds(str2double(tok{1}))
                res = 'hold';
            end
            return;
        end
        tok = regexp(u, '^DOUT\s+OT#\((\d+)\)\s+(ON|OFF)$', 'tokens', 'once');
        if ~isempty(tok)
            n = str2double(tok{1});
            if n < 1 || n > 8
                raiseAlarm(2001, sprintf('OT#(%d) ngoai pham vi 1..8', n));
                res = 'alarm';
                return;
            end
            setOutput(n, strcmp(tok{2}, 'ON'));
            return;
        end
        tok = regexp(u, '^PULSE\s+OT#\((\d+)\)', 'tokens', 'once');
        if ~isempty(tok)
            n = str2double(tok{1});
            tP = parseNumParam(u, 'T', 0.3);
            setOutput(n, true);
            waitSeconds(tP);
            setOutput(n, false);
            return;
        end
        if startsWith(u, 'WAIT ')
            % Luu y: regexp cua MATLAB bo token nam trong nhom tuy chon (?:..(..))?
            % nen tach rieng tham so T= (timeout) o cuoi dong.
            condStr = strtrim(u(6:end));
            tStr = '';
            tokT = regexp(condStr, '\s+T\s*=\s*([\d\.]+)\s*$', 'tokens', 'once');
            if ~isempty(tokT)
                tStr = tokT{1};
                condStr = strtrim(regexprep(condStr, '\s+T\s*=\s*[\d\.]+\s*$', ''));
            end
            res = execWait(condStr, tStr, pc);
            return;
        end
        tok = regexp(u, '^DIN\s+(B\d+)\s+IN#\((\d+)\)$', 'tokens', 'once');
        if ~isempty(tok)
            setVar(tok{1}, double(getInput(str2double(tok{2}))));
            refreshRegList(false);
            return;
        end
        if startsWith(u, 'MSG')
            msg = strtrim(strrep(strtrim(lin(4:end)), '"', ''));
            setStatus(['[MSG] ', msg], 'ok');
            logEvent(['MSG: ', msg]);
            return;
        end

        % --- Thanh ghi ---
        tok = regexp(u, '^(SET|ADD|SUB|MUL|DIV)\s+([IBR]\d+)\s+(\S+)$', 'tokens', 'once');
        if ~isempty(tok)
            a = getVar(tok{2});
            b = getOperand(tok{3});
            if isnan(a) || isnan(b)
                raiseAlarm(2001, sprintf('Toan hang sai (dong %04d): %s', pc - 1, lin));
                res = 'alarm';
                return;
            end
            switch tok{1}
                case 'SET', v = b;
                case 'ADD', v = a + b;
                case 'SUB', v = a - b;
                case 'MUL', v = a * b;
                case 'DIV'
                    if b == 0
                        raiseAlarm(2005, sprintf('Chia cho 0 (dong %04d)', pc - 1));
                        res = 'alarm';
                        return;
                    end
                    v = a / b;
                    if tok{2}(1) ~= 'R', v = fix(v); end
            end
            setVar(tok{2}, v);
            refreshRegList(false);
            updateAll();
            return;
        end
        tok = regexp(u, '^(INC|DEC)\s+([IBR]\d+)$', 'tokens', 'once');
        if ~isempty(tok)
            a = getVar(tok{2});
            if isnan(a)
                raiseAlarm(2001, sprintf('Bien sai (dong %04d): %s', pc - 1, lin));
                res = 'alarm';
                return;
            end
            if strcmp(tok{1}, 'INC'), setVar(tok{2}, a + 1); else, setVar(tok{2}, a - 1); end
            refreshRegList(false);
            updateAll();
            return;
        end

        % --- Phan tu bien vi tri P: SETE / GETE ---
        tok = regexp(u, '^SETE\s+(P\d+)\s*\(\s*([1-6])\s*\)\s+(\S+)$', 'tokens', 'once');
        if ~isempty(tok)
            v = getOperand(tok{3});
            if isnan(v)
                raiseAlarm(2001, sprintf('SETE: gia tri sai (dong %04d)', pc - 1));
                res = 'alarm';
                return;
            end
            vals = zeros(1, 6);
            if isKey(prog.posP, tok{1})
                vals = prog.posP(tok{1});
            elseif isKey(S.posVarsP, tok{1})
                vals = S.posVarsP(tok{1});
            end
            vals(str2double(tok{2})) = v;
            prog.posP(tok{1}) = vals;
            S.posVarsP(tok{1}) = vals;
            return;
        end
        tok = regexp(u, '^GETE\s+([IBR]\d+)\s+(P\d+)\s*\(\s*([1-6])\s*\)$', 'tokens', 'once');
        if ~isempty(tok)
            if isKey(prog.posP, tok{2})
                vals = prog.posP(tok{2});
            elseif isKey(S.posVarsP, tok{2})
                vals = S.posVarsP(tok{2});
            else
                raiseAlarm(2003, sprintf('GETE: bien %s chua khai bao (dong %04d)', tok{2}, pc - 1));
                res = 'alarm';
                return;
            end
            setVar(tok{1}, vals(str2double(tok{3})));
            refreshRegList(false);
            return;
        end

        % --- Dich song song ---
        if strcmp(u, 'SFTOFF')
            S.shiftOn = false;
            return;
        end
        if startsWith(u, 'SFTON')
            [vec, okS] = getShiftVector(u, prog);
            if ~okS
                raiseAlarm(2003, sprintf('SFTON: bien P chua khai bao (dong %04d)', pc - 1));
                res = 'alarm';
                return;
            end
            S.shiftOn = true;
            S.shiftVec = vec;
            setStatus(sprintf('[SFTON] Dich (%.1f, %.1f, %.1f) mm', vec * 1000), 'ok');
            return;
        end

        % --- Truc ngoai EXTA ---
        tok = regexp(u, '^(?:MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A\s*)\s*([-\d\.]+)', 'tokens', 'once');
        if ~isempty(tok)
            res = animateRotary(str2double(tok{1}), parseNumParam(u, 'VJ', 50));
            return;
        end

        % --- Lenh di chuyen ---
        if ~isempty(regexp(u, '^(MOVJ|MOVL|MOVC|IMOV)(\s|$)', 'once'))
            [res, nextPc] = execMotion(u, pc, prog, true);
            return;
        end

        raiseAlarm(2001, sprintf('Lenh khong hop le (dong %04d): %s', pc - 1, lin));
        res = 'alarm';
    end

    function res = execWait(condStr, tStr, pc)
        res = 'next';
        [~, valid] = evalCond(condStr);
        if ~valid
            raiseAlarm(2001, sprintf('WAIT sai cu phap (dong %04d): %s', pc - 1, condStr));
            res = 'alarm';
            return;
        end
        tmo = inf;
        if ~isempty(tStr), tmo = str2double(tStr); end
        t0 = S.simTime;
        shown = false;
        paceStart();
        while true
            if evalCond(condStr), return; end
            if S.simTime - t0 >= tmo - 1e-9
                setStatus(sprintf('[WAIT TIMEOUT] %s sau %.1f s - tiep tuc.', condStr, tmo), 'warn');
                return;
            end
            if ~shown
                setStatus(sprintf('[WAIT] Dang cho %s ...', condStr), 'ok');
                shown = true;
            end
            if ~motionOk()
                res = 'hold';
                return;
            end
            simTick();
        end
    end

    function ok = waitSeconds(t)
        ok = true;
        paceStart();
        for k = 1:round(t / S.simDt)
            if ~motionOk()
                ok = false;
                return;
            end
            simTick();
        end
    end

    function [val, valid] = evalCond(c)
        val = false;
        valid = true;
        c = strtrim(upper(c));
        tok = regexp(c, '^(IN|OT)#\((\d+)\)\s*=\s*(ON|OFF)$', 'tokens', 'once');
        if ~isempty(tok)
            n = str2double(tok{2});
            if strcmp(tok{1}, 'IN')
                cur = getInput(n);
            else
                cur = n >= 1 && n <= 8 && S.out(n);
            end
            val = (cur == strcmp(tok{3}, 'ON'));
            return;
        end
        tok = regexp(c, '^([IBR]\d+)\s*(<>|!=|==|<=|>=|=|<|>)\s*(\S+)$', 'tokens', 'once');
        if ~isempty(tok)
            a = getVar(tok{1});
            b = getOperand(tok{3});
            if isnan(a) || isnan(b)
                valid = false;
                return;
            end
            switch tok{2}
                case {'=', '=='},  val = (a == b);
                case {'<>', '!='}, val = (a ~= b);
                case '<',  val = (a < b);
                case '<=', val = (a <= b);
                case '>',  val = (a > b);
                case '>=', val = (a >= b);
            end
            return;
        end
        valid = false;
    end

    function v = getVar(name)
        v = NaN;
        idx = str2double(name(2:end)) + 1;
        if isnan(idx) || idx < 1 || idx > 100, return; end
        switch upper(name(1))
            case 'I', v = S.regI(idx);
            case 'B', v = S.regB(idx);
            case 'R', v = S.regR(idx);
        end
    end

    function ok = setVar(name, v)
        ok = false;
        idx = str2double(name(2:end)) + 1;
        if isnan(idx) || idx < 1 || idx > 100 || isnan(v), return; end
        switch upper(name(1))
            case 'I', S.regI(idx) = round(max(min(v, 32767), -32768));
            case 'B', S.regB(idx) = round(max(min(v, 255), 0));
            case 'R', S.regR(idx) = v;
            otherwise, return;
        end
        ok = true;
    end

    function v = getOperand(s)
        if ~isempty(regexp(s, '^[IBR]\d+$', 'once'))
            v = getVar(s);
        else
            v = str2double(s);
        end
    end

    function lines = loadSubJobLines(name)
        lines = {};
        cands = {fullfile(S.jobDir, [name, '.JBI']), fullfile(S.jobDir, [name, '.jbi']), ...
                 fullfile(baseDir, [name, '.JBI']), fullfile(baseDir, [name, '.jbi'])};
        for k = 1:numel(cands)
            if isfile(cands{k})
                lines = readLinesFromFile(cands{k});
                return;
            end
        end
        lines = getBuiltinJob(name);
    end

    % =====================================================================
    % GIAI DIEM DICH & NOI SUY CHUYEN DONG
    % =====================================================================
    function [vec, ok] = getShiftVector(u, prog)
        vec = [0; 0; 0];
        ok = false;
        tok = regexp(u, '^SFTON\s+(P\d+)', 'tokens', 'once');
        if isempty(tok), return; end
        if isKey(prog.posP, tok{1})
            vals = prog.posP(tok{1});
        elseif isKey(S.posVarsP, tok{1})
            vals = S.posVarsP(tok{1});
        else
            return;
        end
        vec = vals(1:3)' / 1000;
        if contains(u, 'UF#(1)')
            vec = S.T_world_user1(1:3, 1:3) * vec;
        end
        ok = true;
    end

    function T = poseFromVals(vals, useUser)
        T = eye(4);
        T(1:3, 1:3) = rpy2rotm_local(deg2rad(vals(4)), deg2rad(vals(5)), deg2rad(vals(6)));
        T(1:3, 4) = vals(1:3)' / 1000;
        if useUser
            T = S.T_world_user1 * T;
        end
    end

    function [kind, val] = parseMotionTarget(u, rob, frame, prog)
        useUser = strcmp(frame, 'USER1') || contains(u, 'UF#(1)');
        tokC = regexp(u, '\<(C\d+)\>', 'tokens', 'once');
        if ~isempty(tokC)
            if isKey(prog.posC, tokC{1})
                kind = 'joint';
                val = prog.posC(tokC{1});
            else
                kind = 'undef';
                val = tokC{1};
            end
            return;
        end
        tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
        if ~isempty(tokP)
            if isKey(prog.posP, tokP{1})
                vals = prog.posP(tokP{1});
            elseif isKey(S.posVarsP, tokP{1})
                vals = S.posVarsP(tokP{1});
            else
                kind = 'undef';
                val = tokP{1};
                return;
            end
            kind = 'pose';
            val = poseFromVals(vals, useUser);
            return;
        end
        if ~isempty(regexp(u, '\<[XYZ]\s*=', 'once'))
            [~, Tc] = fkR(rob, S.qDeg(rob, :));
            if useUser
                Tc = inv_tform(S.T_world_user1) * Tc;
            end
            cur = [Tc(1:3, 4)' * 1000, rad2deg(rotm2rpy_local(Tc(1:3, 1:3)))];
            keysXYZ = {'X', 'Y', 'Z', 'RX', 'RY', 'RZ'};
            vals = cur;
            for k = 1:6
                vals(k) = parseNumParam(u, keysXYZ{k}, cur(k));
            end
            kind = 'pose';
            val = poseFromVals(vals, useUser);
            return;
        end
        if ~isempty(regexp(u, '\<(J1|S)\s*=', 'once'))
            qc = S.qDeg(rob, :);
            alt = {'S', 'L', 'U', 'R', 'B', 'T'};
            val = qc;
            for k = 1:6
                val(k) = parseNumParam(u, sprintf('J%d', k), parseNumParam(u, alt{k}, qc(k)));
            end
            kind = 'joint';
            return;
        end
        kind = 'none';
        val = [];
    end

    function T_goal = imovTarget(u, frame, T_cur, prog)
        d = zeros(1, 6);
        tokP = regexp(u, '\<(P\d+)\>', 'tokens', 'once');
        if ~isempty(tokP) && (isKey(prog.posP, tokP{1}) || isKey(S.posVarsP, tokP{1}))
            if isKey(prog.posP, tokP{1}), vals = prog.posP(tokP{1}); else, vals = S.posVarsP(tokP{1}); end
            d(1:3) = vals(1:3);
        else
            keysXYZ = {'X', 'Y', 'Z', 'RX', 'RY', 'RZ'};
            for k = 1:6
                d(k) = parseNumParam(u, keysXYZ{k}, 0);
            end
        end
        dp = d(1:3)' / 1000;
        dRm = rpy2rotm_local(deg2rad(d(4)), deg2rad(d(5)), deg2rad(d(6)));
        T_goal = T_cur;
        if ~isempty(regexp(u, '\<TF\>', 'once'))
            T_goal = T_cur * [dRm, dp; 0 0 0 1];
        elseif strcmp(frame, 'USER1') || contains(u, 'UF#(1)')
            Ru = S.T_world_user1(1:3, 1:3);
            T_goal(1:3, 4) = T_cur(1:3, 4) + Ru * dp;
            T_goal(1:3, 1:3) = (Ru * dRm * Ru') * T_cur(1:3, 1:3);
        else
            T_goal(1:3, 4) = T_cur(1:3, 4) + dp;
            T_goal(1:3, 1:3) = dRm * T_cur(1:3, 1:3);
        end
    end

    function [qGoal, err, code] = targetToJoints(kind, val, rIdx, qSeed)
        qGoal = [];
        err = '';
        code = 0;
        switch kind
            case 'undef'
                err = ['Bien vi tri chua khai bao: ', val];
                code = 2003;
                return;
            case 'none'
                err = 'Lenh di chuyen thieu diem dich';
                code = 2001;
                return;
            case 'joint'
                if ~S.shiftOn
                    lim = S.jointLimitsDeg;
                    if any(val < lim(:, 1)' - 1e-6) || any(val > lim(:, 2)' + 1e-6)
                        err = 'Diem vuot gioi han mem cua khop';
                        code = 3002;
                        return;
                    end
                    qGoal = val;
                    return;
                end
                [~, T] = fkR(rIdx, val);
            case 'pose'
                T = val;
        end
        if S.shiftOn
            T(1:3, 4) = T(1:3, 4) + S.shiftVec;
        end
        [qGoal, ok] = ikR(rIdx, T, qSeed);
        if ~ok
            T(1:3, 1:3) = rotx_3x3(pi);
            [qGoal, ok] = ikR(rIdx, T, qSeed);
        end
        if ~ok
            qGoal = [];
            err = sprintf('Diem (%.0f, %.0f, %.0f) mm ngoai tam voi cua R%d', T(1:3, 4) * 1000, rIdx);
            code = 3001;
        end
    end

    function [res, nextPc] = execMotion(u, pc, prog, allowArc)
        res = 'next';
        nextPc = pc + 1;
        mtype = regexp(u, '^\w+', 'match', 'once');
        rIdx = S.activeRobot;
        qCur = S.qDeg(rIdx, :);
        arcMid = [];
        if strcmp(mtype, 'IMOV')
            [~, T_cur] = fkR(rIdx, qCur);
            T_goal = imovTarget(u, S.runFrame, T_cur, prog);
            [qGoal, ok] = ikR(rIdx, T_goal, qCur);
            if ~ok
                raiseAlarm(3001, sprintf('IMOV ngoai tam voi (dong %04d)', pc - 1));
                res = 'alarm';
                return;
            end
            linType = 'MOVL';
        else
            [kind, val] = parseMotionTarget(u, rIdx, S.runFrame, prog);
            [qGoal, err, code] = targetToJoints(kind, val, rIdx, qCur);
            if ~isempty(err)
                raiseAlarm(code, sprintf('%s (dong %04d)', err, pc - 1));
                res = 'alarm';
                return;
            end
            linType = mtype;
            if strcmp(mtype, 'MOVC')
                linType = 'MOVL';
                if allowArc
                    k2 = pc + 1;
                    while k2 <= numel(prog.lines) && isNoopLine(prog.lines{k2})
                        k2 = k2 + 1;
                    end
                    if k2 <= numel(prog.lines) && startsWith(upper(prog.lines{k2}), 'MOVC')
                        u2 = upper(prog.lines{k2});
                        [kind2, val2] = parseMotionTarget(u2, rIdx, S.runFrame, prog);
                        [qEnd, err2] = targetToJoints(kind2, val2, rIdx, qGoal);
                        if isempty(err2)
                            [~, Tmid] = fkR(rIdx, qGoal);
                            arcMid = Tmid(1:3, 4);
                            qGoal = qEnd;
                            u = u2;
                            nextPc = k2 + 1;
                            linType = 'MOVC';
                        end
                    end
                end
            end
        end
        untilCond = '';
        tokU = regexp(u, '\sUNTIL\s+((?:IN|OT)#\(\d+\)\s*=\s*(?:ON|OFF))', 'tokens', 'once');
        if ~isempty(tokU)
            untilCond = tokU{1};
        end
        T = motionDuration(linType, u, qCur, qGoal, rIdx, arcMid);
        res = moveRobot(rIdx, qGoal, linType, T, arcMid, untilCond);
        if strcmp(res, 'hold')
            nextPc = pc;
        end
    end

    function f = speedFactor()
        if strcmp(S.mode, 'PLAY')
            f = S.ovrPct / 100;
        else
            fs = [0.10 0.25 0.50 1.00];
            f = fs(S.spdLevel);
        end
    end

    function T = motionDuration(linType, u, q0, q1, rIdx, arcMid)
        if strcmp(linType, 'MOVJ')
            vj = min(max(parseNumParam(u, 'VJ', 25), 0.1), 100);
            T = max(abs(q1 - q0) ./ (S.jointMaxSpd * vj / 100));
        else
            v = parseNumParam(u, 'V', 100);
            if strcmp(S.mode, 'TEACH')
                v = min(v, 250);
            end
            v = max(v, 1);
            [~, T0] = fkR(rIdx, q0);
            [~, T1] = fkR(rIdx, q1);
            if isempty(arcMid)
                dist = norm(T1(1:3, 4) - T0(1:3, 4));
            else
                dist = norm(arcMid - T0(1:3, 4)) + norm(T1(1:3, 4) - arcMid);
            end
            ang = norm(rotm2axangVec_local(T0(1:3, 1:3)' * T1(1:3, 1:3)));
            T = max(dist * 1000 / v, rad2deg(ang) / 180);
        end
        T = max(T / speedFactor(), 0.15);
    end

    function res = moveRobot(rIdx, qGoal, linType, T, arcMid, untilCond)
        res = 'next';
        q0 = S.qDeg(rIdx, :);
        [~, T0] = fkR(rIdx, q0);
        [~, T1] = fkR(rIdx, qGoal);
        p0 = T0(1:3, 4);
        p1 = T1(1:3, 4);
        R0 = T0(1:3, 1:3);
        wRot = rotm2axangVec_local(R0' * T1(1:3, 1:3));
        arcFcn = [];
        if ~isempty(arcMid)
            arcFcn = makeArc3(p0, arcMid, p1);
        end
        qPrev = q0;
        nSteps = max(1, ceil(T / S.simDt - 1e-9));
        paceStart();
        for k = 1:nSteps
            if ~motionOk()
                res = 'hold';
                updateAll();
                return;
            end
            s = k / nSteps;
            uu = 0.5 * (1 - cos(pi * s));
            if k == nSteps
                q = qGoal;
            elseif strcmp(linType, 'MOVJ')
                q = q0 + uu * (qGoal - q0);
            else
                if isempty(arcFcn)
                    p = p0 + uu * (p1 - p0);
                else
                    p = arcFcn(uu);
                end
                Tst = eye(4);
                Tst(1:3, 1:3) = R0 * axang2rotm_local(uu * wRot);
                Tst(1:3, 4) = p;
                [q, ok] = ikR(rIdx, Tst, qPrev);
                if ~ok || max(abs(q - qPrev)) > 30
                    q = q0 + uu * (qGoal - q0);
                end
            end
            [okS, why] = checkSafety(rIdx, q);
            if ~okS
                code = 4001;
                if contains(why, 'GIAO THOA'), code = 4002; end
                if contains(why, 'MOI TRUONG'), code = 4003; end
                raiseAlarm(code, why);
                res = 'alarm';
                return;
            end
            S.qDeg(rIdx, :) = q;
            qPrev = q;
            simTick();
            if ~isempty(untilCond) && evalCond(untilCond)
                setStatus(sprintf('[UNTIL] %s -> dung chuyen dong.', untilCond), 'ok');
                updateAll();
                return;
            end
        end
        updateAll();
    end

    function res = runTeachMove(rIdx, qGoal, mtype, spd)
        S.busy = true;
        S.holdReq = false;
        if strcmp(mtype, 'MOVJ')
            u = sprintf('MOVJ VJ=%.1f', spd);
        else
            u = sprintf('MOVL V=%.1f', spd);
        end
        T = motionDuration(mtype, u, S.qDeg(rIdx, :), qGoal, rIdx, []);
        res = moveRobot(rIdx, qGoal, mtype, T, [], '');
        S.busy = false;
        if strcmp(res, 'hold') && isempty(S.alarm) && ~S.eStop
            setStatus('[HOLD] Da dung chuyen dong.', 'warn', false);
        end
        S.holdReq = false;
        updateAll();
    end

    function res = animateRotary(angGoal, vj)
        res = 'next';
        angGoal = min(max(angGoal, -180), 180);
        a0 = S.rotaryAngleDeg;
        vj = min(max(vj, 1), 100);
        T = max(abs(angGoal - a0) / (360 * vj / 100) / speedFactor(), 0.15);
        nSteps = max(1, ceil(T / S.simDt - 1e-9));
        paceStart();
        for k = 1:nSteps
            if ~motionOk()
                res = 'hold';
                updateAll();
                return;
            end
            uu = 0.5 * (1 - cos(pi * k / nSteps));
            rotateTableTo(a0 + uu * (angGoal - a0));
            simTick();
        end
        updateAll();
    end

    % =====================================================================
    % VA CHAM: MO HINH KHOI CAU CUA ROBOT + VAT CAN TRONG PHONG THI NGHIEM
    % =====================================================================
    function [C, R] = robotSpheres(rIdx, qDeg)
        % Robot duoc xap xi bang chuoi khoi cau doc cac khau (canh tay tren,
        % canh tay duoi, co tay, dau hut) + mau dang duoc hut (neu co).
        [TL, Ttcp] = fkR(rIdx, qDeg);
        O2 = TL{3}(1:3, 4);
        O3 = TL{4}(1:3, 4);
        O4 = TL{5}(1:3, 4);
        T0p = TL{7} * [0; 0; -0.040; 1];
        P0 = T0p(1:3);
        zT = Ttcp(1:3, 3);
        [C1, R1] = segSpheres(O2, O3, 0.035);
        [C2, R2] = segSpheres(O3, O4, 0.030);
        [C3, R3] = segSpheres(O4, P0, 0.028);
        sTool = [0.012; 0.025; 0.038];
        C4 = (P0 + zT * sTool')';
        R4 = 0.012 * ones(3, 1);
        C = [C1; C2; C3; C4];
        R = [R1; R2; R3; R4];
        if strcmp(S.sampleState, sprintf('r%d_grip', rIdx))
            C = [C; heldCenter(Ttcp)];
            R = [R; 0.018];
        end
    end

    function c = heldCenter(Ttcp)
        p = Ttcp * [S.gripOffset(:); 1];
        c = p(1:3)';
    end

    function [pen, name, box] = envPenetration(C, R)
        % Do ngam sau lon nhat (m) cua cac khoi cau vao vat can. pen <= 0: khong cham.
        pen = -inf;
        name = '';
        box = [];
        obs = S.obstacles;
        for k = 1:numel(obs)
            p = max(R - distPtsToBox(C, obs(k).mn, obs(k).mx));
            if p > pen
                pen = p;
                name = obs(k).name;
                box = [obs(k).mn; obs(k).mx];
            end
        end
        for k = find(S.rackSlots)
            ps = getRackSlotPos(k);
            mn = [ps(1:2) - 0.012, -0.016];
            mx = [ps(1:2) + 0.012, 0.026];
            p = max(R - distPtsToBox(C, mn, mx));
            if p > pen
                pen = p;
                name = sprintf('Mau trong o khay %d', k);
                box = [mn; mx];
            end
        end
        [mn, mx, resting] = sampleBox();
        if resting
            % Dau hut cao su cho phep ep nhe 4 mm len nap mau
            p = max(R - distPtsToBox(C, mn, mx)) - 0.004;
            if p > pen
                pen = p;
                name = 'Phoi mau';
                box = [mn; mx];
            end
        end
    end

    function [mn, mx, resting] = sampleBox()
        c = S.samplePos;
        resting = any(strcmp(S.sampleState, {'conv1', 'conv2', 'rotary', 'free', 'fallen'}));
        if strcmp(S.sampleState, 'fallen')
            mn = [c(1:2) - 0.024, c(3) - 0.018];
            mx = [c(1:2) + 0.024, c(3) + 0.018];
        else
            mn = [c(1:2) - 0.018, c(3) - 0.018];
            mx = [c(1:2) + 0.018, c(3) + 0.028];
        end
    end

    function [ok, why] = checkSafety(rIdx, qDeg)
        ok = true;
        why = '';
        other = 3 - rIdx;
        [Cn, Rn] = robotSpheres(rIdx, qDeg);
        haveCur = false;
        if S.collEnable
            [Co, Ro] = robotSpheres(other, S.qDeg(other, :));
            gapN = minGap(Cn, Rn, Co, Ro);
            if gapN < S.collClear
                [Cc, Rc] = robotSpheres(rIdx, S.qDeg(rIdx, :));
                haveCur = true;
                if gapN <= minGap(Cc, Rc, Co, Ro) + 1e-9
                    ok = false;
                    why = sprintf('Nguy co VA CHAM R1-R2 (khe ho %.0f mm)', gapN * 1000);
                    noteBlocked([]);
                    return;
                end
            end
        end
        if S.envCollEnable
            [pen, name, bx] = envPenetration(Cn, Rn);
            if pen > S.envTol
                if ~haveCur
                    [Cc, Rc] = robotSpheres(rIdx, S.qDeg(rIdx, :));
                end
                penC = envPenetration(Cc, Rc);
                if pen > penC + 1e-6
                    ok = false;
                    why = sprintf('VA CHAM MOI TRUONG: R%d cham "%s" (ngam %.1f mm)', rIdx, name, pen * 1000);
                    noteBlocked(bx);
                    return;
                end
            end
        end
        if S.zoneEnable
            [~, Tn] = fkR(rIdx, qDeg);
            [~, Tc] = fkR(rIdx, S.qDeg(rIdx, :));
            [~, To] = fkR(other, S.qDeg(other, :));
            if inZone(Tn(1:3, 4)) && ~inZone(Tc(1:3, 4)) && inZone(To(1:3, 4))
                ok = false;
                why = sprintf('VUNG GIAO THOA Truc A dang bi R%d chiem', other);
                noteBlocked([]);
                return;
            end
        end
        if S.hitVisible
            hideHitBox();
        end
    end

    function g = minGap(Ca, Ra, Cb, Rb)
        D = sqrt(sum((permute(Ca, [1 3 2]) - permute(Cb, [3 1 2])).^2, 3)) - (Ra + Rb');
        g = min(D(:));
    end

    function noteBlocked(bx)
        if S.lab.id > 0
            S.lab.blocked = S.lab.blocked + 1;
        end
        if ~isempty(bx)
            showHitBox(bx);
        end
    end

    function showHitBox(bx)
        set(G.hHitBox, 'Vertices', boxVertices(bx(1, :), bx(2, :)), 'Visible', 'on');
        S.hitVisible = true;
    end

    function hideHitBox()
        set(G.hHitBox, 'Visible', 'off');
        S.hitVisible = false;
    end

    % =====================================================================
    % VAT LY GAP - DAT MAU (CO KIEM TRA DO CHINH XAC)
    % =====================================================================
    function tryPickSample(rIdx, T_tcp)
        if ~any(strcmp(S.sampleState, {'conv1', 'conv2', 'rotary', 'free'}))
            setStatus(sprintf('[DOUT OT#(%d) ON] R%d bat hut - khong co mau de hut.', rIdx, rIdx), 'ok');
            return;
        end
        pTcp = T_tcp(1:3, 4)';
        zT = T_tcp(1:3, 3)';
        c = S.samplePos;
        capTop = c(3) + 0.028;
        dxy = norm(pTcp(1:2) - c(1:2));
        dz = pTcp(3) - capTop;
        tilt = acosd(max(min(-zT(3), 1), -1));
        if dxy <= 0.006 && dz >= -0.004 && dz <= 0.005 && tilt <= 15
            S.sampleState = sprintf('r%d_grip', rIdx);
            off = inv_tform(T_tcp) * [c(:); 1];
            S.gripOffset = off(1:3)';
            setStatus(sprintf('[HUT OK] R%d hut mau: lech XY %.1f mm, Z %+.1f mm, nghieng %.1f deg.', ...
                rIdx, dxy * 1000, dz * 1000, tilt), 'ok');
        else
            setStatus(sprintf('[HUT TRUOT] R%d: lech XY %.1f mm (<=6), Z %+.1f mm (-4..+5), nghieng %.0f deg -> khong hut duoc!', ...
                rIdx, dxy * 1000, dz * 1000, tilt), 'warn');
        end
    end

    function [surf, kind, tgt, slot] = findSupport(xy)
        slot = 0;
        tgt = [];
        for k = 1:6
            ps = getRackSlotPos(k);
            d = norm(xy - ps(1:2));
            if d <= 0.006 && ~S.rackSlots(k)
                surf = -0.016; kind = 'rack'; tgt = ps(1:2); slot = k;
                return;
            elseif d <= 0.020 && S.rackSlots(k)
                surf = 0.026; kind = 'rackbusy'; tgt = ps(1:2); slot = k;
                return;
            end
        end
        if xy(1) >= 0.70 && xy(1) <= 0.86 && xy(2) >= -0.08 && xy(2) <= 0.04
            dd = arrayfun(@(k) norm(xy - getRackSlotPos(k) * [1 0; 0 1; 0 0]), 1:6);
            [~, slot] = min(dd);
            ps = getRackSlotPos(slot);
            surf = -0.0245; kind = 'racktop'; tgt = ps(1:2);
            return;
        end
        rc = [0.22, 0.26];
        if norm(xy - rc) <= 0.085
            a = deg2rad(S.rotaryAngleDeg);
            surf = 0.003; kind = 'rotary';
            tgt = rc + ([cos(a), -sin(a); sin(a), cos(a)] * [0; -0.07])';
            return;
        end
        if xy(1) >= 0.34 && xy(1) <= 0.94 && abs(xy(2) - 0.26) <= 0.055
            surf = 0.003; kind = 'conv2'; tgt = [xy(1), 0.26];
            return;
        end
        if abs(xy(1) - 0.22) <= 0.055 && xy(2) >= -0.42 && xy(2) <= 0.14
            surf = 0.003; kind = 'conv1'; tgt = [0.22, xy(2)];
            return;
        end
        surf = -0.057; kind = 'free';
    end

    function placeSample(rIdx, T_tcp)
        c = heldCenter(T_tcp);
        bottom = c(3) - 0.018;
        [surf, kind, tgt, slot] = findSupport(c(1:2));
        drop = max(bottom - surf, 0);
        errXY = NaN;
        if ~isempty(tgt)
            errXY = norm(c(1:2) - tgt);
        end
        fallen = drop > 0.030 || strcmp(kind, 'rackbusy');
        names = struct('rack', 'o khay', 'rackbusy', 'o khay DA CO MAU', 'racktop', 'mat khay (LECH O)', ...
            'rotary', 'Truc A', 'conv1', 'Bang tai 1', 'conv2', 'Bang tai 2', 'free', 'mat ban');
        if fallen
            if strcmp(kind, 'rackbusy'), surf = -0.0245; end
            S.sampleState = 'fallen';
            S.samplePos = [c(1:2), surf + 0.018];
        else
            switch kind
                case 'rack'
                    S.rackSlots(slot) = true;
                    S.sampleState = 'none';
                    S.samplePos = [tgt, 0.002];
                case {'rotary', 'conv1', 'conv2'}
                    S.sampleState = kind;
                    S.samplePos = [c(1:2), surf + 0.018];
                otherwise
                    S.sampleState = 'free';
                    S.samplePos = [c(1:2), surf + 0.018];
            end
        end
        ok = ~fallen && ~any(strcmp(kind, {'free', 'racktop'})) && drop <= 0.005 && ...
            (isnan(errXY) || errXY <= 0.005);
        rec = struct('t', S.simTime, 'kind', kind, 'err', errXY * 1000, 'drop', drop * 1000, ...
            'ok', ok, 'robot', rIdx, 'slot', slot);
        S.places{end+1} = rec;
        if S.running && ~isempty(S.lastRun)
            S.lastRun.places{end+1} = rec;
        end
        if fallen
            setStatus(sprintf('[MAU ROI DO] R%d tha mau tai %s tu do cao %.0f mm!', rIdx, names.(kind), drop * 1000), 'warn');
        elseif ok
            setStatus(sprintf('[DAT MAU] R%d -> %s | sai so %.1f mm | tha %.1f mm', rIdx, names.(kind), ...
                max(errXY, 0) * 1000, drop * 1000), 'ok');
        else
            setStatus(sprintf('[DAT MAU - CHUA DAT] R%d -> %s | sai so %.1f mm | tha %.1f mm', rIdx, names.(kind), ...
                errXY * 1000, drop * 1000), 'warn');
        end
    end

    % =====================================================================
    % DONG HO MO PHONG CO DINH (dt = 20 ms) & DIEU TOC THOI GIAN THUC
    % =====================================================================
    function paceStart()
        S.paceTic = tic;
        S.paceSim0 = S.simTime;
        S.lastRenderWall = -inf;
    end

    function simTick()
        S.simTime = S.simTime + S.simDt;
        stepWorld(S.simDt);
        recordSample();
        renderAndPace();
    end

    function renderAndPace()
        % Ve toi da 30 hinh/s; neu cham hon thoi gian thuc thi bo bot khung hinh
        % (van ve it nhat ~7 hinh/s) de dong ho mo phong bam kip dong ho that.
        wall = toc(S.paceTic);
        sinceRender = wall - S.lastRenderWall;
        if isinf(S.rtFactor)
            doRender = sinceRender >= 1/12;
        else
            behind = wall > (S.simTime - S.paceSim0) / S.rtFactor + 0.02;
            doRender = (~behind && sinceRender >= 1/30) || sinceRender >= 0.15;
        end
        if doRender
            updateAll();
            S.lastRenderWall = toc(S.paceTic);
        end
        if ~isinf(S.rtFactor)
            target = (S.simTime - S.paceSim0) / S.rtFactor;
            wall = toc(S.paceTic);
            if wall < target - 0.015
                % Chi nhuong CPU khi di truoc >= 15 ms (moi lan pause co chi phi co dinh)
                pause(target - wall);
            elseif wall - target > 0.5
                % May tinh khong theo kip -> dat lai moc (thoi gian mo phong van dung)
                S.paceSim0 = S.simTime;
                S.paceTic = tic;
                S.lastRenderWall = 0;
            end
        end
    end

    function advanceInstr()
        % Moi lenh khong chuyen dong ton 4 ms thoi gian mo phong
        S.simTime = S.simTime + 0.004;
        stepWorld(0.004);
        recordSample();
        if isinf(S.rtFactor)
            drawnow limitrate;
        else
            pause(0.012 / S.rtFactor);
        end
    end

    function onSimSpeed(src, ~)
        vals = [1 2 5 Inf];
        S.rtFactor = vals(src.Value);
        setStatus(sprintf('[SIM] Toc do mo phong: %s (thoi gian chu ky van tinh theo dong ho mo phong).', ...
            src.String{src.Value}), 'ok');
    end

    function setSimSpeed(f)
        vals = [1 2 5 Inf];
        [~, k] = min(abs(vals - f));
        if isinf(f), k = 4; end
        UI.popSim.Value = k;
        S.rtFactor = vals(k);
    end

    % =====================================================================
    % GHI DU LIEU / XUAT CSV / VE DO THI
    % =====================================================================
    function recordSample()
        if ~S.recOn || ~(S.running || S.busy), return; end
        if S.rec.n >= size(S.rec.data, 1)
            if S.rec.n >= 300000, return; end
            S.rec.data = [S.rec.data; nan(10000, S.rec.nCols)];
        end
        [~, T1] = fkR(1, S.qDeg(1, :));
        [~, T2] = fkR(2, S.qDeg(2, :));
        ins = zeros(1, 8);
        for n = 1:8
            ins(n) = getInput(n);
        end
        lineNo = -1;
        if ~isempty(S.ctx) && S.ctx.isMain
            lineNo = S.ctx.pc - 1;
        end
        S.rec.n = S.rec.n + 1;
        S.rec.data(S.rec.n, :) = [S.simTime, lineNo, S.activeRobot, S.qDeg(1, :), S.qDeg(2, :), ...
            T1(1:3, 4)' * 1000, T2(1:3, 4)' * 1000, S.rotaryAngleDeg, double(S.out), ins, S.samplePos * 1000];
    end

    function onToggleRec(src, ~)
        S.recOn = logical(src.Value);
        setStatus(sprintf('[DATA] Ghi du lieu: %s', onOff(S.recOn)), 'ok');
    end

    function onClearRec(~, ~)
        S.rec.data = nan(10000, S.rec.nCols);
        S.rec.n = 0;
        setStatus('[DATA] Da xoa du lieu ghi.', 'ok');
        updateAll();
    end

    function onExportCSV(~, ~)
        if S.rec.n == 0
            setStatus('[DATA] Chua co du lieu - hay chay job hoac FWD truoc.', 'warn', false);
            return;
        end
        [fName, fPath] = uiputfile({'*.csv', 'CSV (*.csv)'}, 'Xuat du lieu mo phong', ...
            fullfile(S.jobDir, sprintf('DATA_%s.csv', S.jobName)));
        if isequal(fName, 0), return; end
        exportCSVTo(fullfile(fPath, fName));
    end

    function exportCSVTo(p)
        cols = getRecColumns();
        fid = fopen(p, 'w', 'n', 'UTF-8');
        if fid == -1
            setStatus(['[DATA] Khong ghi duoc file: ', p], 'err');
            return;
        end
        fprintf(fid, '%s\r\n', strjoin(cols, ','));
        fmt = [repmat('%.4f,', 1, numel(cols) - 1), '%.4f\r\n'];
        fprintf(fid, fmt, S.rec.data(1:S.rec.n, :)');
        fclose(fid);
        setStatus(sprintf('[DATA] Da xuat %d dong (%d cot) ra %s', S.rec.n, numel(cols), p), 'ok');
        logEvent(['Xuat du lieu CSV: ', p]);
    end

    function onPlotData(~, ~)
        n = S.rec.n;
        if n < 2
            setStatus('[DATA] Chua co du lieu de ve - hay chay job truoc.', 'warn', false);
            return;
        end
        D = S.rec.data(1:n, :);
        t = D(:, 1);
        % Bang mau phan loai (dark) da kiem tra CVD - gan theo thu tu co dinh
        pal = double([0x39 0x87 0xE5; 0xD9 0x59 0x26; 0x19 0x9E 0x70; 0xC9 0x85 0x00; 0xD5 0x51 0x81; 0x0C 0xA3 0x0C]) / 255;   % hex literal la uint8 -> ep double
        cSurf = double([0x1A 0x1A 0x19]) / 255;
        cInk = double([0xF0 0xEF 0xEC]) / 255;
        cInk2 = double([0xC3 0xC2 0xB7]) / 255;
        f2 = figure('Name', sprintf('Du lieu mo phong - %s', S.jobName), 'NumberTitle', 'off', ...
            'Color', cSurf, 'Units', 'normalized', 'Position', [0.06 0.06 0.84 0.84]);
        tl = tiledlayout(f2, 3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
        title(tl, sprintf('JOB %s - %d mau, t = %.2f .. %.2f s (dong ho mo phong)', S.jobName, n, t(1), t(end)), ...
            'Color', cInk, 'FontWeight', 'bold', 'Interpreter', 'none');
        axs = gobjects(1, 5);
        specs = {4, 'R1 - Goc khop (deg)', S.jointNames; 10, 'R2 - Goc khop (deg)', S.jointNames; ...
                 16, 'R1 - Vi tri TCP (mm, WORLD)', {'X', 'Y', 'Z'}; 19, 'R2 - Vi tri TCP (mm, WORLD)', {'X', 'Y', 'Z'}};
        for k = 1:4
            a = nexttile(tl);
            styleDataAxes(a, cSurf, cInk, cInk2);
            c0 = specs{k, 1};
            names = specs{k, 3};
            for m = 1:numel(names)
                plot(a, t, D(:, c0 + m - 1), 'Color', pal(m, :), 'LineWidth', 1.5);
            end
            title(a, specs{k, 2}, 'Color', cInk);
            legend(a, names, 'TextColor', cInk, 'Color', cSurf, 'EdgeColor', cInk2 * 0.4, 'Location', 'eastoutside');
            axs(k) = a;
        end
        a = nexttile(tl, [1 2]);
        styleDataAxes(a, cSurf, cInk, cInk2);
        hOT = gobjects(1, 8);
        hIN = gobjects(1, 8);
        for k = 1:8
            hOT(k) = stairs(a, t, D(:, 22 + k) * 0.7 + (16 - k), 'Color', pal(1, :), 'LineWidth', 1.5);
            hIN(k) = stairs(a, t, D(:, 30 + k) * 0.7 + (8 - k), 'Color', pal(2, :), 'LineWidth', 1.5);
        end
        yt = 0:15;
        ylab = [arrayfun(@(k) sprintf('IN#%d', k), 8:-1:1, 'UniformOutput', false), ...
                arrayfun(@(k) sprintf('OT#%d', k), 8:-1:1, 'UniformOutput', false)];
        set(a, 'YTick', yt + 0.35, 'YTickLabel', ylab, 'YLim', [-0.3 16]);
        title(a, 'Gian do I/O (muc cao = ON)', 'Color', cInk);
        xlabel(a, 'Thoi gian mo phong (s)', 'Color', cInk2);
        legend(a, [hOT(1), hIN(1)], {'OT# dau ra', 'IN# dau vao'}, 'TextColor', cInk, 'Color', cSurf, ...
            'EdgeColor', cInk2 * 0.4, 'Location', 'eastoutside');
        axs(5) = a;
        xlabel(axs(3), 'Thoi gian mo phong (s)', 'Color', cInk2);
        xlabel(axs(4), 'Thoi gian mo phong (s)', 'Color', cInk2);
        linkaxes(axs, 'x');
        xlim(axs(1), [t(1), max(t(end), t(1) + 0.1)]);
    end

    % =====================================================================
    % BAI THI NGHIEM AO: THIET LAP - CHAM DIEM - BAO CAO
    % =====================================================================
    function rr = newRunRecord()
        rr = struct();
        rr.job = S.jobName;
        rr.jobLines = S.jobLines;
        rr.mode = S.mode;
        rr.startSim = S.simTime;
        rr.endSim = NaN;
        rr.stopReason = '';
        rr.alarms = 0;
        rr.outEverOn = false(1, 8);
        rr.cycleTimes = [];
        rr.minOvr = S.ovrPct;
        rr.places = {};
    end

    function onLabSelect(src, ~)
        ex = getLabExercises(S.lab3Target, S.lab3Baseline);
        k = src.Value;
        UI.lblLabDesc.String = ex(k).desc;
        if S.lab.id ~= k
            UI.lblLabScore.String = sprintf('BAI %d - nhan BAT DAU BAI de thiet lap phong thi nghiem.', k);
            UI.lstLabResult.String = {''};
        end
    end

    function onLabStart(~, ~)
        if isBusy()
            setStatus('[LAB] Nhan HOLD va doi robot dung truoc.', 'warn', false);
            return;
        end
        k = UI.popLab.Value;
        ex = getLabExercises(S.lab3Target, S.lab3Baseline);
        if S.eStop
            setStatus('[LAB] Nha E-STOP truoc khi bat dau bai.', 'warn', false);
            return;
        end
        resetCellState();
        S.fault.in1Stuck = false;
        set(G.hTarget, 'Visible', 'off');
        onSetMode('TEACH');
        onSelectCoord('WORLD');
        onChangeRobotIdx(1);
        setCycleMode('1CYCLE');
        switch k
            case 1
                S.lab.targetT = S.T_world_user1 * trvec2tform_local([0.040, -0.060, 0.090]) * rotx_tform(pi);
                set(G.hTarget, 'Matrix', S.lab.targetT, 'Visible', 'on');
            case 2
                setJobLines(ex(2).starter, false);
            case 3
                S.jobFile = jbiFileDefault;
                setJobLines(getDefaultInformProgram(), false);
                setOverride(100);
            case 4
                setJobLines(ex(4).starter, false);
                S.fault.in1Stuck = true;
        end
        S.rec.data = nan(10000, S.rec.nCols);
        S.rec.n = 0;
        S.lastRun = [];
        S.places = {};
        S.lab.id = k;
        S.lab.startSim = S.simTime;
        S.lab.startTime = datetime('now');
        S.lab.alarms = 0;
        S.lab.blocked = 0;
        S.lab.result = {};
        UI.lblLabScore.String = sprintf('DANG LAM BAI %d - %s', k, ex(k).title);
        UI.lstLabResult.String = {''};
        setStatus(sprintf('[LAB] Bat dau %s. Doc yeu cau trong tab THI NGHIEM.', ex(k).title), 'ok');
        logEvent(sprintf('Bat dau bai thi nghiem %d: %s', k, ex(k).title));
        updateAll();
    end

    function onLabEnd(~, ~)
        if isBusy(), return; end
        S.lab.id = 0;
        S.fault.in1Stuck = false;
        set(G.hTarget, 'Visible', 'off');
        UI.lblLabScore.String = 'Khong co bai dang lam.';
        setStatus('[LAB] Da ket thuc bai thi nghiem, go bo loi gia lap.', 'ok');
        updateAll();
    end

    function rows = onLabGrade(~, ~)
        rows = {};
        if isBusy()
            setStatus('[LAB] Dung chuong trinh (HOLD) truoc khi cham.', 'warn', false);
            return;
        end
        if S.lab.id == 0
            setStatus('[LAB] Chon bai va nhan BAT DAU BAI truoc.', 'warn', false);
            return;
        end
        rows = gradeExercise(S.lab.id);
        S.lab.result = rows;
        pass = cell2mat(rows(:, 3));
        counted = ~isnan(pass);
        nOk = sum(pass(counted) == 1);
        nAll = sum(counted);
        items = cell(size(rows, 1), 1);
        for k = 1:size(rows, 1)
            if isnan(rows{k, 3})
                tag = '[INFO] ';
            elseif rows{k, 3}
                tag = '[DAT]  ';
            else
                tag = '[CHUA] ';
            end
            items{k} = sprintf('%s%-42s %s', tag, rows{k, 1}, rows{k, 2});
        end
        UI.lstLabResult.String = items;
        UI.lstLabResult.Value = 1;
        if nOk == nAll
            verdict = 'DAT';
        else
            verdict = 'CHUA DAT';
        end
        UI.lblLabScore.String = sprintf('KET QUA BAI %d: %d/%d tieu chi -> %s', S.lab.id, nOk, nAll, verdict);
        setStatus(sprintf('[LAB] Bai %d: %d/%d tieu chi dat -> %s', S.lab.id, nOk, nAll, verdict), ...
            onOff(nOk == nAll, 'ok', 'warn'));
        logEvent(sprintf('Cham bai %d: %d/%d -> %s', S.lab.id, nOk, nAll, verdict));
    end

    function rows = gradeExercise(id)
        rows = cell(0, 3);
        lr = S.lastRun;
        ran = ~isempty(lr) && lr.startSim >= S.lab.startSim;
        if id >= 2 && ~ran
            rows(end+1, :) = {'Da chay job trong bai', 'chua chay (PLAY > START)', 0};
            return;
        end
        switch id
            case 1
                [~, T] = fkR(1, S.qDeg(1, :));
                ep = norm(T(1:3, 4) - S.lab.targetT(1:3, 4)) * 1000;
                ea = rad2deg(norm(rotm2axangVec_local(S.lab.targetT(1:3, 1:3)' * T(1:3, 1:3))));
                rows(end+1, :) = {'Sai so vi tri TCP R1', sprintf('%.2f mm (<= 2.0)', ep), ep <= 2.0};
                rows(end+1, :) = {'Sai so huong dau hut', sprintf('%.2f deg (<= 2.0)', ea), ea <= 2.0};
                rows(end+1, :) = {'Khong phat sinh alarm', sprintf('%d alarm', S.lab.alarms), S.lab.alarms == 0};
                rows(end+1, :) = {'Lan jog bi chan do va cham', sprintf('%d lan', S.lab.blocked), NaN};
            case 2
                rows(end+1, :) = {'Chay PLAY toi END', sprintf('%s / %s', lr.mode, lr.stopReason), ...
                    strcmp(lr.mode, 'PLAY') && strcmp(lr.stopReason, 'end')};
                rows(end+1, :) = {'Khong alarm khi chay', sprintf('%d alarm', lr.alarms), lr.alarms == 0};
                pl = lastPlaceOfKind(lr.places, 'rotary');
                rows(end+1, :) = {'Mau nam tren Truc A', S.sampleState, strcmp(S.sampleState, 'rotary')};
                if isempty(pl)
                    rows(end+1, :) = {'Sai so dat so voi vong muc tieu', 'khong co lan dat len Truc A', 0};
                    rows(end+1, :) = {'Do cao tha mau', '-', 0};
                else
                    rows(end+1, :) = {'Sai so dat so voi vong muc tieu', sprintf('%.2f mm (<= 5.0)', pl.err), pl.err <= 5};
                    rows(end+1, :) = {'Do cao tha mau', sprintf('%.2f mm (<= 5.0)', pl.drop), pl.drop <= 5};
                end
                hasWait = any(contains(upper(lr.jobLines), 'WAIT IN#(1)'));
                rows(end+1, :) = {'Job co cho cam bien WAIT IN#(1)', onOff(hasWait, 'co', 'khong'), hasWait};
            case 3
                rows(end+1, :) = {'Chay PLAY voi OVR = 100%', sprintf('%s, OVR min %d%%', lr.mode, lr.minOvr), ...
                    strcmp(lr.mode, 'PLAY') && lr.minOvr == 100};
                rows(end+1, :) = {'Ket thuc END, khong alarm', sprintf('%s, %d alarm', lr.stopReason, lr.alarms), ...
                    strcmp(lr.stopReason, 'end') && lr.alarms == 0};
                nOk = 0;
                worst = 0;
                for k = 1:numel(lr.places)
                    p = lr.places{k};
                    if strcmp(p.kind, 'rack')
                        worst = max([worst, p.err, p.drop]);
                        if p.ok, nOk = nOk + 1; end
                    end
                end
                rows(end+1, :) = {'3 mau vao dung o khay (<= 5 mm)', sprintf('%d mau dat, xau nhat %.2f mm', nOk, worst), nOk >= 3};
                if isempty(lr.cycleTimes)
                    rows(end+1, :) = {'Thoi gian chu ky (mo phong)', 'khong co chu ky hoan chinh', 0};
                else
                    ct = lr.cycleTimes(end);
                    rows(end+1, :) = {'Thoi gian chu ky (mo phong)', ...
                        sprintf('%.2f s (<= %.1f s, mau %.1f s)', ct, S.lab3Target, S.lab3Baseline), ct <= S.lab3Target};
                end
            case 4
                dur = lr.endSim - lr.startSim;
                rows(end+1, :) = {'Loi cam bien IN#1 duoc gia lap', onOff(S.fault.in1Stuck, 'co', 'khong'), NaN};
                rows(end+1, :) = {'Khong treo: dung bang END/PAUSE <= 20 s', sprintf('%s sau %.1f s', lr.stopReason, dur), ...
                    any(strcmp(lr.stopReason, {'end', 'pause'})) && dur <= 20};
                rows(end+1, :) = {'Robot khong bat hut OT#(1)', onOff(lr.outEverOn(1), 'da bat', 'khong bat'), ~lr.outEverOn(1)};
                rows(end+1, :) = {'Bat den canh bao OT#(7)', onOff(lr.outEverOn(7), 'da bat', 'khong bat'), lr.outEverOn(7)};
                rows(end+1, :) = {'Bang tai 1 (OT#3) da tat', onOff(S.out(3), 'van chay', 'da tat'), ~S.out(3)};
                rows(end+1, :) = {'Khong alarm khi chay', sprintf('%d alarm', lr.alarms), lr.alarms == 0};
        end
        for k = 1:size(rows, 1)
            if islogical(rows{k, 3}), rows{k, 3} = double(rows{k, 3}); end
        end
    end

    function pl = lastPlaceOfKind(places, kind)
        pl = [];
        for k = numel(places):-1:1
            if strcmp(places{k}.kind, kind)
                pl = places{k};
                return;
            end
        end
    end

    function onLabReport(~, ~)
        if isempty(S.lab.result)
            setStatus('[LAB] Hay CHAM DIEM truoc khi xuat bao cao.', 'warn', false);
            return;
        end
        [fName, fPath] = uiputfile({'*.txt', 'Bao cao (*.txt)'}, 'Xuat bao cao thi nghiem', ...
            fullfile(S.jobDir, sprintf('BAOCAO_BAI%d_%s.txt', S.lab.id, char(datetime('now', 'Format', 'yyyyMMdd_HHmm')))));
        if isequal(fName, 0), return; end
        writeLabReport(fullfile(fPath, fName));
    end

    function writeLabReport(p)
        ex = getLabExercises(S.lab3Target, S.lab3Baseline);
        rows = S.lab.result;
        L = {'=== BAO CAO THI NGHIEM AO - YASKAWA MOTOMINI LAB WORKCELL ==='; ...
             ['Sinh vien      : ', strtrim(UI.edtStudent.String)]; ...
             ['Thoi gian      : ', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'))]; ...
             ['Bai thi nghiem : ', ex(S.lab.id).title]; ...
             ['Ket qua        : ', UI.lblLabScore.String]; ''; '--- TIEU CHI ---'};
        for k = 1:size(rows, 1)
            if isnan(rows{k, 3}), tag = 'INFO'; elseif rows{k, 3}, tag = 'DAT '; else, tag = 'CHUA'; end
            L{end+1, 1} = sprintf('[%s] %-42s %s', tag, rows{k, 1}, rows{k, 2}); %#ok<AGROW>
        end
        lr = S.lastRun;
        if ~isempty(lr)
            L = [L; {''; '--- LAN CHAY GAN NHAT ---'; ...
                sprintf('Job %s | %s | OVR min %d%% | ket thuc: %s | %d alarm', lr.job, lr.mode, lr.minOvr, lr.stopReason, lr.alarms); ...
                sprintf('Thoi gian mo phong: %.2f -> %.2f s', lr.startSim, lr.endSim)}];
            for k = 1:numel(lr.places)
                pp = lr.places{k};
                L{end+1, 1} = sprintf('  Dat mau R%d t=%.2f s -> %s | sai so %.2f mm | tha %.2f mm | %s', ...
                    pp.robot, pp.t, pp.kind, pp.err, pp.drop, onOff(pp.ok, 'OK', 'LOI')); %#ok<AGROW>
            end
            L = [L; {''; '--- JOB DA CHAY ---'}; lr.jobLines(:)];
        end
        writeLinesToFile(p, L);
        setStatus(['[LAB] Da xuat bao cao: ', p], 'ok');
        logEvent(['Xuat bao cao thi nghiem: ', p]);
    end

    % =====================================================================
    % CAP NHAT TOAN BO CANH 3D VA GIAO DIEN TEACH PENDANT
    % =====================================================================
    function updateAll()
        if isempty(fig) || ~isvalid(fig) || ~isfield(G, 'hLinkR1'), return; end

        % 1. FK 2 robot
        [TL1, Ttcp1] = fkR(1, S.qDeg(1, :));
        [TL2, Ttcp2] = fkR(2, S.qDeg(2, :));
        for k = 1:7
            set(G.hLinkR1(k), 'Matrix', TL1{k});
            set(G.hLinkR2(k), 'Matrix', TL2{k});
        end
        set(G.hTcpFrameR1, 'Matrix', Ttcp1);
        set(G.hTcpFrameR2, 'Matrix', Ttcp2);

        % 2. Ban xoay Truc A
        set(G.hRotary, 'Matrix', trvec2tform_local([0.22, 0.26, -0.025]) * rotz_tform(deg2rad(S.rotaryAngleDeg)));

        % 3. Phoi mau (dang hut: giu nguyen do lech luc hut; do: nam ngang; vao khay: an)
        if strcmp(S.sampleState, 'r1_grip')
            S.samplePos = heldCenter(Ttcp1);
        elseif strcmp(S.sampleState, 'r2_grip')
            S.samplePos = heldCenter(Ttcp2);
        end
        if strcmp(S.sampleState, 'fallen')
            set(G.hSample, 'Matrix', trvec2tform_local(S.samplePos) * rotx_tform(pi/2));
        else
            set(G.hSample, 'Matrix', trvec2tform_local(S.samplePos));
        end
        setIfChanged(G.hSample, 'Visible', onOff(strcmp(S.sampleState, 'none'), 'off', 'on'));
        for m = 1:6
            setIfChanged(G.hRackSamples(m), 'Visible', onOff(S.rackSlots(m), 'on', 'off'));
        end

        % 4. Vet TCP
        tcpP = {Ttcp1(1:3, 4)', Ttcp2(1:3, 4)'};
        hTr = [G.hTrailR1, G.hTrailR2];
        for r = 1:2
            tr = S.trail{r};
            if isempty(tr) || norm(tcpP{r} - tr(end, :)) > 0.002
                tr = [tr; tcpP{r}]; %#ok<AGROW>
                if size(tr, 1) > 300, tr(1, :) = []; end
                S.trail{r} = tr;
                set(hTr(r), 'XData', tr(:, 1), 'YData', tr(:, 2), 'ZData', tr(:, 3));
            end
        end

        % 5. Den thap, bang tai, may phan tich
        alarmOn = S.eStop || ~isempty(S.alarm);
        blinkOn = mod(floor(now * 86400 * 2), 2) == 0; %#ok<TNOW1>
        cRed = [0.3 0.08 0.08]; cYel = [0.3 0.25 0.05]; cGrn = [0.05 0.25 0.08];
        if alarmOn, cRed = [1.0 0.1 0.1]; end
        if ~alarmOn && (~S.servoOn || S.out(7) && blinkOn || (strcmp(S.mode, 'PLAY') && ~S.running))
            cYel = [1.0 0.85 0.1];
        end
        if ~alarmOn && S.servoOn
            if S.running, cGrn = [0.1 1.0 0.3]; else, cGrn = [0.08 0.55 0.18]; end
        end
        setIfChanged(G.hLightRed, 'FaceColor', cRed);
        setIfChanged(G.hLightYel, 'FaceColor', cYel);
        setIfChanged(G.hLightGreen, 'FaceColor', cGrn);
        setIfChanged(G.hBelt1, 'FaceColor', onOff(S.out(3), [0.30 0.62 0.40], [0.18 0.22 0.20]));
        setIfChanged(G.hBelt2, 'FaceColor', onOff(S.out(4), [0.30 0.55 0.65], [0.18 0.22 0.24]));
        setIfChanged(G.hAnalyzerScreen, 'FaceColor', onOff(S.out(6), [0.20 0.95 0.40], [0.10 0.65 0.85]));

        setIfChanged(G.hSafetyGlass, 'Visible', onOff(S.showSafetyGlass, 'on', 'off'));
        setIfChanged(G.hFramesGroup, 'Visible', onOff(S.showFrames, 'on', 'off'));
        setIfChanged(G.hZone, 'Visible', onOff(S.showZone && S.zoneEnable, 'on', 'off'));

        % 6. Sliders / o nhap / nut ngoai vi
        rIdx = S.activeRobot;
        qCur = S.qDeg(rIdx, :);
        for j = 1:6
            setIfChanged(UI.sldJoint(j), 'Value', qCur(j));
            setIfChanged(UI.edtJoint(j), 'String', sprintf('%.1f', qCur(j)));
        end
        setIfChanged(UI.sldRotary, 'Value', S.rotaryAngleDeg);
        setIfChanged(UI.edtRotary, 'String', sprintf('%.1f', S.rotaryAngleDeg));
        setIfChanged(UI.btnGrip, 'String', sprintf('OT#%d HUT: %s', rIdx, onOff(S.out(rIdx))));
        setIfChanged(UI.btnGrip, 'BackgroundColor', onOff(S.out(rIdx), [0.15 0.72 0.35], [0.35 0.35 0.40]));
        setIfChanged(UI.btnConv1, 'String', sprintf('BT1: %s', onOff(S.out(3))));
        setIfChanged(UI.btnConv1, 'BackgroundColor', onOff(S.out(3), [0.15 0.72 0.35], [0.14 0.40 0.28]));
        setIfChanged(UI.btnConv2, 'String', sprintf('BT2: %s', onOff(S.out(4))));
        setIfChanged(UI.btnConv2, 'BackgroundColor', onOff(S.out(4), [0.15 0.72 0.35], [0.10 0.36 0.45]));
        setIfChanged(UI.btnDoor, 'String', onOff(S.doorClosed, 'CUA AN TOAN: DONG', 'CUA AN TOAN: MO'));
        setIfChanged(UI.btnDoor, 'BackgroundColor', onOff(S.doorClosed, [0.20 0.50 0.30], [0.75 0.25 0.15]));
        setIfChanged(UI.btnAnalyzer, 'String', onOff(S.analyzerReady, 'MAY PT: SAN SANG', 'MAY PT: BAN'));

        % 7. Den I/O
        inVals = false(1, 8);
        for n = 1:8
            inVals(n) = getInput(n);
        end
        ioSnap = [S.out, inVals, ~isnan(S.inForce), S.fault.in1Stuck];
        if ~isfield(S, 'ioCache') || ~isequal(ioSnap, S.ioCache)
            S.ioCache = ioSnap;
            outNames = getOutputNames();
            inNames = getInputNames();
            for n = 1:8
                set(UI.btnOut(n), 'String', sprintf('OT#(%d) %-18s %s', n, outNames{n}, onOff(S.out(n))), ...
                    'BackgroundColor', onOff(S.out(n), [0.15 0.65 0.30], [0.30 0.30 0.34]));
                fTag = '';
                if ~isnan(S.inForce(n)), fTag = ' (F)'; end
                if n == 1 && S.fault.in1Stuck, fTag = ' (LOI)'; end
                inBg = onOff(inVals(n), [0.15 0.55 0.75], [0.30 0.30 0.34]);
                if ~isnan(S.inForce(n)), inBg = onOff(inVals(n), [0.70 0.45 0.10], [0.45 0.30 0.20]); end
                set(UI.btnIn(n), 'String', sprintf('IN#(%d) %-18s %s%s', n, inNames{n}, onOff(inVals(n)), fTag), ...
                    'BackgroundColor', inBg);
            end
        end
        refreshRegList(false);

        % 8. Man hinh LCD
        if rIdx == 1, T_tcp = Ttcp1; else, T_tcp = Ttcp2; end
        if strcmp(S.coordMode, 'USER1')
            T_disp = inv_tform(S.T_world_user1) * T_tcp;
            frameTag = sprintf('R%d USER#1', rIdx);
        else
            T_disp = T_tcp;
            frameTag = sprintf('R%d WORLD ', rIdx);
        end
        posMM = T_disp(1:3, 4) * 1000;
        rpyDeg = rad2deg(rotm2rpy_local(T_disp(1:3, 1:3)));
        setIfChanged(UI.lblJointDRO, 'String', sprintf( ...
            'R%d JOINT: S:%6.1f° | L:%6.1f° | U:%6.1f° | R:%6.1f° | B:%6.1f° | T:%6.1f°', rIdx, qCur));
        setIfChanged(UI.lblCartDRO, 'String', sprintf( ...
            '%s: X:%6.1f Y:%6.1f Z:%6.1f mm | Rx:%6.1f° Ry:%6.1f° Rz:%6.1f°', frameTag, posMM, rpyDeg));
        setIfChanged(UI.lblIODRO, 'String', sprintf( ...
            'EXTA:%6.1f° | OT1-8:%s | IN1-8:%s | I000:%3d | KHAY:%d/6 | SFT:%s', ...
            S.rotaryAngleDeg, sprintf('%d', S.out), sprintf('%d', inVals), S.regI(1), sum(S.rackSlots), onOff(S.shiftOn)));
        if S.running
            runState = 'RUNNING';
        elseif S.busy
            runState = 'MOVING';
        elseif ~isempty(S.ctx)
            runState = 'HOLD';
        else
            runState = 'IDLE';
        end
        if ~isempty(S.cycleSimStart) && S.running
            tCyc = S.simTime - S.cycleSimStart;
        else
            tCyc = S.lastCycleTime;
        end
        if ~isempty(S.alarm)
            runLine = sprintf('!! %s  (nhan RESET)', S.alarm);
        else
            spdNames = {'INCH', 'LOW', 'MED', 'HIGH'};
            runLine = sprintf('%s | %s | JOB:%s | %s | SPD:%s OVR:%d%% | CK#%d %.2fs | t=%.2fs', ...
                S.mode, runState, S.jobName, S.cycleMode, spdNames{S.spdLevel}, S.ovrPct, S.cycleCount, tCyc, S.simTime);
        end
        setIfChanged(UI.lblRunDRO, 'String', runLine);
        setIfChanged(UI.lblRunDRO, 'ForegroundColor', onOff(isempty(S.alarm), [0.55 0.90 1.0], [1.0 0.45 0.45]));

        % 9. Tab du lieu
        if S.rec.n > 0
            recSpan = S.rec.data(S.rec.n, 1) - S.rec.data(1, 1);
        else
            recSpan = 0;
        end
        setIfChanged(UI.lblSimInfo, 'String', sprintf( ...
            'Dong ho mo phong t = %.2f s  |  Ban ghi: %d dong (%.1f s)  |  Chu ky gan nhat: %.2f s', ...
            S.simTime, S.rec.n, recSpan, S.lastCycleTime));

        drawnow limitrate;
    end

end

%% ========================================================================
% TRANG THAI BAN DAU CUA HE THONG
% ========================================================================
function S = createInitialState(baseDir, jbiFile)
    % Gioi han khop theo motomini_macro.xacro (deg)
    S.jointLimitsDeg = [
        -170.0,  170.0;   % J1 (S)
         -85.0,   90.0;   % J2 (L)
         -50.0,   90.0;   % J3 (U)
        -140.0,  140.0;   % J4 (R)
         -30.0,  210.0;   % J5 (B)
        -360.0,  360.0    % J6 (T)
    ];
    S.jointNames = {'S (J1)', 'L (J2)', 'U (J3)', 'R (J4)', 'B (J5)', 'T (J6)'};
    S.jointMaxSpd = [315 315 420 600 600 600];   % deg/s - MotoMINI

    % Vi tri robot & he toa do theo motomini_workcell.xacro
    S.T_world_r1 = eye(4);
    S.T_world_r2 = trvec2tform_local([0.58, 0.14, 0.0]) * rotz_tform(pi/2);
    S.userFrameDef = [220 0 0 30];                % X, Y, Z (mm), Rz (deg)
    S.T_world_user1 = userFrameFromDef(S.userFrameDef);
    S.ufTeachPts = nan(3, 3);
    S.toolOffsetMM = [0 0 50];                    % TOOL#0: dau hut 50 mm duoi tool0
    S.homeDeg = [0, 15, 25, 0, -10, 0; 0, 15, 25, 0, -10, 0];

    S.qDeg = S.homeDeg;
    S.rotaryAngleDeg = 0;
    S.activeRobot = 1;
    S.coordMode = 'WORLD';
    S.servoOn = true;
    S.eStop = false;
    S.alarm = '';
    S.mode = 'TEACH';
    S.cycleMode = '1CYCLE';
    S.ovrPct = 50;
    S.spdLevel = 3;
    S.running = false;
    S.busy = false;
    S.holdReq = false;

    % I/O & thanh ghi
    S.out = false(1, 8);
    S.inForce = nan(1, 8);
    S.doorClosed = true;
    S.analyzerReady = true;
    S.regI = zeros(1, 100);
    S.regB = zeros(1, 100);
    S.regR = zeros(1, 100);
    S.regCache = [];
    S.ioCache = [];
    S.posVarsP = containers.Map('KeyType', 'char', 'ValueType', 'any');
    S.varKeys = {};
    S.shiftOn = false;
    S.shiftVec = [0; 0; 0];
    S.runFrame = 'WORLD';

    % Hien thi
    S.showSafetyGlass = true;
    S.showFrames = true;
    S.showPath = true;
    S.showZone = true;
    S.trail = {zeros(0, 3), zeros(0, 3)};
    S.pathPts = zeros(0, 3);
    S.pathRob = zeros(0, 1);
    S.orbitOn = false;
    S.orbitP0 = [0 0];
    S.orbitV0 = [0 0];
    S.keyJog = false;

    % Phoi mau, bang tai, khay
    S.samplePos = [0.22, -0.32, 0.021];
    S.sampleState = 'conv1';     % conv1 | r1_grip | rotary | r2_grip | conv2 | free | fallen | none
    S.rackSlots = false(1, 6);   % 6 o khay mau
    S.gripOffset = [0 0 0.028];  % tam mau trong he TCP khi dang hut (ghi lai do lech luc hut)
    S.places = {};
    S.conv1StopY = -0.10;
    S.conv2StopX = 0.64;
    S.convSpeed = 0.15;          % m/s
    S.lastWorldTic = tic;

    % An toan
    S.zoneEnable = true;
    S.zoneCenter = [0.22, 0.26, 0.13];
    S.zoneSize = [0.20, 0.20, 0.26];
    S.collEnable = true;
    S.collClear = 0.005;         % khe ho toi thieu R1-R2 (m)
    S.envCollEnable = true;      % va cham robot - vat the trong phong
    S.envTol = 0.0015;           % dung sai ngam (m)
    S.obstacles = getLabObstacles();
    S.hitVisible = false;

    % Dong ho mo phong & ghi du lieu
    S.simTime = 0;
    S.simDt = 0.02;              % buoc mo phong co dinh 20 ms
    S.rtFactor = 1;              % 1x, 2x, 5x, Inf (toi da)
    S.paceTic = tic;
    S.paceSim0 = 0;
    S.lastRenderWall = -inf;
    S.recOn = true;
    S.rec.nCols = numel(getRecColumns());
    S.rec.data = nan(10000, S.rec.nCols);
    S.rec.n = 0;
    S.lastRun = [];

    % Phong thi nghiem: bai tap, cham diem, loi gia lap
    S.lab = struct('id', 0, 'startSim', 0, 'startTime', datetime('now'), 'alarms', 0, ...
        'blocked', 0, 'targetT', eye(4), 'result', {{}});
    S.lab3Baseline = 38.1;       % thoi gian chu ky job mau (OVR 100%, dong ho mo phong)
    S.lab3Target = 32.0;         % muc tieu bai 3 (~84% job mau)
    S.fault.in1Stuck = false;

    % Job
    S.jobLines = getDefaultInformProgram();
    S.jobDir = baseDir;
    S.jobFile = jbiFile;
    S.jobName = 'LAB_WORKCELL_AUTO';
    S.prog = compileJob({});
    S.cursor = 1;
    S.ctx = [];
    S.stack = {};
    S.pendingCall = [];
    S.undo = {};
    S.textMode = false;
    S.lineEditAuto = '';
    S.cycleCount = 0;
    S.cycleSimStart = [];
    S.lastCycleTime = 0;
    S.log = {};
    S.vjTeach = 50;
    S.vTeach = 150;
end

%% ========================================================================
% CHUONG TRINH YASKAWA INFORM III (.JBI) MAU CHO PHONG THI NGHIEM
% ========================================================================
function lines = getDefaultInformProgram()
    lines = {
        '/JOB'
        '//NAME LAB_WORKCELL_AUTO'
        '//POS'
        ''' --- Bien khop C (S,L,U,R,B,T deg) & bien De-cac P (X,Y,Z mm, Rx,Ry,Rz deg) ---'
        ''' Z diem gap/dat = cao do dinh nap mau: 49 mm tren bang tai / Truc A, 30 mm tai o khay'
        'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
        'P000=220.0,-100.0,110.0,180.0,0.0,0.0'
        'P001=220.0,-100.0,49.0,180.0,0.0,0.0'
        'P002=220.0,190.0,110.0,180.0,0.0,0.0'
        'P003=220.0,190.0,49.0,180.0,0.0,0.0'
        'P004=290.0,260.0,110.0,180.0,0.0,0.0'
        'P005=290.0,260.0,49.0,180.0,0.0,0.0'
        'P006=420.0,260.0,110.0,180.0,0.0,0.0'
        'P007=420.0,260.0,49.0,180.0,0.0,0.0'
        'P008=640.0,260.0,110.0,180.0,0.0,0.0'
        'P009=640.0,260.0,49.0,180.0,0.0,0.0'
        'P010=735.0,-45.0,95.0,180.0,0.0,0.0'
        'P011=735.0,-45.0,30.0,180.0,0.0,0.0'
        'P020=0.0,0.0,0.0,0.0,0.0,0.0'
        '//INST'
        '///DATE 2026/11/24 08:00'
        '///COMM Yaskawa MotoMINI Lab Automation INFORM III (v3)'
        'NOP'
        ''' 0. Khoi tao: I000 = dem mau, I002 = o khay tiep theo (giu lai neu khay chua trong)'
        'SET I000 0'
        'JUMP *KHAYCU IF IN#(6)=OFF'
        'SET I002 0'
        '*KHAYCU'
        'CALL JOB:LAB_HOME_ALL'
        '*CYCLE'
        'JUMP *RACKFULL IF I002>=6'
        'MSG "Bat dau chu ky xet nghiem mau"'
        ''' 1. Cap phoi, Bang tai 1 chay toi cam bien IN#1'
        'PULSE OT#(5)'
        'EXTA=0.0'
        'DOUT OT#(3) ON'
        'WAIT IN#(1)=ON T=5.00'
        'DOUT OT#(3) OFF'
        'JUMP *LOIBT1 IF IN#(1)=OFF'
        ''' 2. R1 gap mau tu Bang tai 1 dat vao vong muc tieu tren Truc A'
        'SETROBOT 1'
        'MOVJ P000 VJ=60.00'
        'MOVL P001 V=150.0'
        'DOUT OT#(1) ON'
        'WAIT IN#(2)=ON T=1.00'
        'JUMP *LOIHUT IF IN#(2)=OFF'
        'MOVL P000 V=250.0'
        'MOVJ P002 VJ=60.00'
        'MOVL P003 V=150.0'
        'DOUT OT#(1) OFF'
        'MOVL P002 V=250.0'
        'MOVJ C00000 VJ=50.00'
        ''' 3. Quay Truc A +90 do sang tram R2'
        'EXTA=90.0'
        'WAIT IN#(4)=ON T=1.00'
        ''' 4. R2 gap mau tu Truc A dat len Bang tai 2'
        'SETROBOT 2'
        'MOVJ P004 VJ=60.00'
        'MOVL P005 V=150.0'
        'DOUT OT#(2) ON'
        'WAIT IN#(3)=ON T=1.00'
        'JUMP *LOIHUT IF IN#(3)=OFF'
        'MOVL P004 V=250.0'
        'MOVJ P006 VJ=60.00'
        'MOVL P007 V=150.0'
        'DOUT OT#(2) OFF'
        'MOVL P006 V=250.0'
        ''' 5. Bang tai 2 dua mau toi cam bien IN#5'
        'DOUT OT#(4) ON'
        'WAIT IN#(5)=ON T=5.00'
        'DOUT OT#(4) OFF'
        ''' 6. R2 gap mau, xep vao o khay I002: cot = I002 mod 3 (X +45 mm), hang = I002 / 3 (Y +50 mm)'
        'MOVJ P008 VJ=60.00'
        'MOVL P009 V=150.0'
        'DOUT OT#(2) ON'
        'WAIT IN#(3)=ON T=1.00'
        'JUMP *LOIHUT IF IN#(3)=OFF'
        'MOVL P008 V=250.0'
        'SET I003 I002'
        'DIV I003 3'
        'SET I005 I003'
        'MUL I005 3'
        'SET I004 I002'
        'SUB I004 I005'
        'SET R001 I004'
        'MUL R001 45.0'
        'SET R002 I003'
        'MUL R002 50.0'
        'SETE P020 (1) R001'
        'SETE P020 (2) R002'
        'SFTON P020'
        'MOVJ P010 VJ=60.00'
        'MOVL P011 V=100.0'
        'DOUT OT#(2) OFF'
        'MOVL P010 V=250.0'
        'SFTOFF'
        ''' Lui ve tren BT2 truoc khi ve Home: tranh quet canh tay qua May phan tich'
        'MOVJ P008 VJ=60.00'
        'MOVJ C00000 VJ=50.00'
        'PULSE OT#(6) T=0.50'
        ''' 7. Dem mau va lap lai 3 lan'
        'INC I002'
        'INC I000'
        'JUMP *CYCLE IF I000<3'
        'MSG "Hoan thanh 3 mau xet nghiem"'
        'JUMP *FIN'
        ''' --- Xu ly loi ---'
        '*LOIBT1'
        'DOUT OT#(3) OFF'
        'DOUT OT#(7) ON'
        'MSG "LOI: khong thay phoi tai IN#1 - kiem tra Bang tai 1"'
        'PAUSE'
        'DOUT OT#(7) OFF'
        'JUMP *CYCLE'
        '*LOIHUT'
        'DOUT OT#(1) OFF'
        'DOUT OT#(2) OFF'
        'DOUT OT#(7) ON'
        'MSG "LOI: hut mau khong thanh cong - kiem tra diem gap"'
        'JUMP *FIN'
        '*RACKFULL'
        'MSG "Khay Lab day 6/6 - hay XOA KHAY (thay khay moi) trong tab I/O"'
        '*FIN'
        'END'
    };
end

function lines = getBuiltinJob(name)
    % Thu vien job con co san (dung khi khong tim thay file .JBI cung ten)
    switch upper(name)
        case 'LAB_HOME_ALL'
            lines = {
                '/JOB'
                '//NAME LAB_HOME_ALL'
                '//POS'
                'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
                '//INST'
                'NOP'
                'SETROBOT 1'
                'MOVJ C00000 VJ=50.00'
                'SETROBOT 2'
                'MOVJ C00000 VJ=50.00'
                'SETROBOT 1'
                'RET'
                'END'
            };
        otherwise
            lines = {};
    end
end

function items = getInstructionTemplates()
    items = {
        '-- Mau lenh INFORM --'
        'DOUT OT#(1) ON'
        'DOUT OT#(1) OFF'
        'PULSE OT#(5) T=0.30'
        'WAIT IN#(1)=ON T=5.00'
        'TIMER T=0.50'
        'SETROBOT 2'
        'EXTA=90.0'
        'IMOV X=0.0 Y=0.0 Z=50.0 V=100.0'
        'MOVJ X=200.0 Y=0.0 Z=100.0 VJ=50.00'
        'MOVL C00000 V=100.0 UNTIL IN#(1)=ON'
        'SET I000 0'
        'INC I000'
        'ADD I001 5'
        'DIN B000 IN#(1)'
        '*LOOP'
        'JUMP *LOOP IF I000<6'
        'CALL JOB:LAB_HOME_ALL'
        'RET'
        'PAUSE IF IN#(7)=OFF'
        'MSG "Thong bao"'
        'SFTON P020'
        'SFTOFF'
        'SETE P020 (1) R001'
        'GETE R000 P001 (3)'
        'UF#(1)'
        'UF#(0)'
        ''' Ghi chu'
    };
end

function names = getOutputNames()
    names = {'Van hut R1', 'Van hut R2', 'Bang tai 1', 'Bang tai 2', ...
             'Cap phoi (xung)', 'Kich may PT', 'Den/coi bao', 'Du phong'};
end

function names = getInputNames()
    names = {'Phoi cuoi BT1', 'Hut OK R1', 'Hut OK R2', 'Mau tren Truc A', ...
             'Phoi cuoi BT2', 'Khay Lab trong', 'Cua an toan dong', 'May PT san sang'};
end

%% ========================================================================
% BIEN DICH & KIEM TRA CU PHAP JOB INFORM
% ========================================================================
function prog = compileJob(lines)
    lines = cellstr(lines);
    lines = lines(:);
    prog.name = '';
    prog.raw = lines;
    prog.lines = {};
    prog.rawIdx = zeros(0, 1);
    prog.labels = containers.Map('KeyType', 'char', 'ValueType', 'double');
    prog.posC = containers.Map('KeyType', 'char', 'ValueType', 'any');
    prog.posP = containers.Map('KeyType', 'char', 'ValueType', 'any');
    prog.posRaw = containers.Map('KeyType', 'char', 'ValueType', 'double');
    instIdx = find(strcmpi(strtrim(lines), '//INST'), 1);
    if isempty(instIdx)
        regionStart = 1;
    else
        regionStart = instIdx + 1;
    end
    for i = 1:numel(lines)
        lin = strtrim(lines{i});
        if isempty(lin), continue; end
        tokN = regexp(lin, '^//NAME\s+(\S+)', 'tokens', 'once', 'ignorecase');
        if ~isempty(tokN)
            prog.name = upper(tokN{1});
            continue;
        end
        tokV = regexp(lin, '^([CP])(\d+)\s*=\s*([-+\d\.eE,\s]+)$', 'tokens', 'once', 'ignorecase');
        if ~isempty(tokV)
            vals = sscanf(strrep(tokV{3}, ',', ' '), '%f')';
            name = upper([tokV{1}, tokV{2}]);
            if name(1) == 'C' && numel(vals) >= 6
                prog.posC(name) = vals(1:6);
                prog.posRaw(name) = i;
            elseif name(1) == 'P' && numel(vals) >= 3
                if numel(vals) < 6
                    vals = [vals(1:3), 180, 0, 0];
                end
                prog.posP(name) = vals(1:6);
                prog.posRaw(name) = i;
            end
            continue;
        end
        if startsWith(lin, '/') || i < regionStart
            continue;
        end
        prog.lines{end+1, 1} = lin;
        prog.rawIdx(end+1, 1) = i;
        if startsWith(lin, '*')
            lbl = upper(regexp(lin, '^\*\w+', 'match', 'once'));
            if ~isempty(lbl)
                prog.labels(lbl) = numel(prog.lines);
            end
        end
    end
end

function err = validateInstr(u)
    err = '';
    u = strtrim(upper(u));
    if isempty(u) || startsWith(u, '''') || startsWith(u, '//') || ...
            any(strcmp(u, {'NOP', 'END', 'RET', 'SFTOFF', 'PAUSE'})) || ~isempty(regexp(u, '^\*\w+$', 'once'))
        return;
    end
    tokIf = regexp(u, '^(JUMP|CALL|RET|PAUSE)(.*?)\s+IF\s+(.+)$', 'tokens', 'once');
    if ~isempty(tokIf)
        if ~isValidCondSyntax(tokIf{3})
            err = ['Dieu kien IF sai: ', tokIf{3}];
            return;
        end
        u = strtrim([tokIf{1}, tokIf{2}]);
        if any(strcmp(u, {'RET', 'PAUSE'})), return; end
    end
    tokW = regexp(u, '^WAIT\s+(.+?)(?:\s+T\s*=\s*[\d\.]+)?$', 'tokens', 'once');
    if ~isempty(tokW)
        if ~isValidCondSyntax(tokW{1})
            err = ['Dieu kien WAIT sai: ', tokW{1}];
        end
        return;
    end
    pats = {
        '^(SETROBOT|ROBOT)\s+[12]$'
        '^UF#\([01]\)$'
        '^FRAME\s+(USER|WORLD|BASE)'
        '^TIMER\s+T\s*=\s*[\d\.]+$'
        '^DOUT\s+OT#\([1-8]\)\s+(ON|OFF)$'
        '^PULSE\s+OT#\([1-8]\)(\s+T\s*=\s*[\d\.]+)?$'
        '^DIN\s+B\d{1,3}\s+IN#\([1-8]\)$'
        '^MSG\s+.+'
        '^JUMP\s+\*\w+$'
        '^CALL\s+JOB:\w+$'
        '^(SET|ADD|SUB|MUL|DIV)\s+[IBR]\d{1,3}\s+(-?[\d\.]+|[IBR]\d{1,3})$'
        '^(INC|DEC)\s+[IBR]\d{1,3}$'
        '^SFTON\s+P\d+(\s+UF#\(1\))?$'
        '^SETE\s+P\d+\s*\(\s*[1-6]\s*\)\s+(-?[\d\.]+|[IBR]\d{1,3})$'
        '^GETE\s+[IBR]\d{1,3}\s+P\d+\s*\(\s*[1-6]\s*\)$'
        '^(MOVJ\s+EXTA\s*=|EXTA\s*=|ROTATE_A\s*)\s*-?[\d\.]+'
        '^(MOVJ|MOVL|MOVC|IMOV)\s+.+'
    };
    for k = 1:numel(pats)
        if ~isempty(regexp(u, pats{k}, 'once'))
            return;
        end
    end
    err = 'Lenh khong hop le / sai cu phap';
end

function ok = isValidCondSyntax(c)
    c = strtrim(upper(c));
    ok = ~isempty(regexp(c, '^(IN|OT)#\(\d+\)\s*=\s*(ON|OFF)$', 'once')) || ...
         ~isempty(regexp(c, '^[IBR]\d{1,3}\s*(<>|!=|==|<=|>=|=|<|>)\s*(-?[\d\.]+|[IBR]\d{1,3})$', 'once'));
end

function tf = isNoopLine(lin)
    u = strtrim(lin);
    tf = isempty(u) || startsWith(u, '''') || startsWith(u, '//');
end

%% ========================================================================
% PHONG THI NGHIEM AO: VAT CAN, COT DU LIEU, BAI THI NGHIEM
% ========================================================================
function obs = getLabObstacles()
    % Vat can dang hop (AABB, m) lay tu kich thuoc trong motomini_workcell.xacro
    defs = {
        'Mat ban thi nghiem', [-0.280 -0.570 -0.100], [1.120  0.530 -0.057]
        'Be do R1',           [-0.085 -0.085 -0.060], [0.085  0.085  0.000]
        'Be do R2',           [ 0.495  0.055 -0.060], [0.665  0.225  0.000]
        'Bang tai 1',         [ 0.150 -0.420 -0.060], [0.290  0.140  0.003]
        'Bang tai 2',         [ 0.340  0.190 -0.060], [0.940  0.330  0.003]
        'Chan phoi BT1',      [ 0.155 -0.081  0.001], [0.285 -0.073  0.031]
        'Chan phoi BT2',      [ 0.659  0.195  0.001], [0.667  0.325  0.031]
        'Cam bien IN#1',      [ 0.294 -0.106  0.000], [0.306 -0.094  0.050]
        'Cam bien IN#5',      [ 0.634  0.334  0.000], [0.646  0.346  0.050]
        'Dia xoay Truc A',    [ 0.135  0.175 -0.050], [0.305  0.345  0.003]
        'Khay mau',           [ 0.700 -0.080 -0.060], [0.860  0.040 -0.0245]
        'May phan tich',      [ 0.878  0.130 -0.060], [1.090  0.390  0.200]
        'Tu dieu khien',      [-0.230 -0.450 -0.060], [-0.003 -0.270 0.180]
        'Cot den bao',        [-0.165  0.335 -0.060], [-0.115  0.385 0.330]
        'Vach kinh sau',      [-0.260  0.495 -0.060], [1.100  0.505  0.380]
        'Vach kinh trai',     [-0.265 -0.540 -0.060], [-0.255 0.500  0.380]
        'Vach kinh phai',     [ 1.095 -0.540 -0.060], [1.105  0.500  0.380]
    };
    obs = struct('name', defs(:, 1), 'mn', defs(:, 2), 'mx', defs(:, 3));
end

function cols = getRecColumns()
    cols = [{'t_s', 'line', 'robot'}, ...
        arrayfun(@(k) sprintf('R1_J%d_deg', k), 1:6, 'UniformOutput', false), ...
        arrayfun(@(k) sprintf('R2_J%d_deg', k), 1:6, 'UniformOutput', false), ...
        {'R1_X_mm', 'R1_Y_mm', 'R1_Z_mm', 'R2_X_mm', 'R2_Y_mm', 'R2_Z_mm', 'EXTA_deg'}, ...
        arrayfun(@(k) sprintf('OT%d', k), 1:8, 'UniformOutput', false), ...
        arrayfun(@(k) sprintf('IN%d', k), 1:8, 'UniformOutput', false), ...
        {'SAMPLE_X_mm', 'SAMPLE_Y_mm', 'SAMPLE_Z_mm'}];
end

function ex = getLabExercises(lab3Target, lab3Baseline)
    ex = struct('title', {}, 'desc', {}, 'starter', {});
    ex(1).title = 'BAI 1 - Jog & he toa do USER#1';
    ex(1).desc = {
        'MUC TIEU: Dung cac he toa do JOINT / WORLD / USER#1 de dua TCP cua R1 toi diem dich (truc toa do mau vang "DICH" trong 3D).'
        'DIEM DICH (he USER#1): X = 40.0, Y = -60.0, Z = 90.0 mm; dau hut thang dung, xoay theo USER#1 (Rx = 180, Ry = 0, Rz = 0 trong USER#1).'
        'YEU CAU: Che do TEACH, chi dung jog (khong chay job). Chon COORD = USER#1 de doc toa do tren LCD, ha toc do INCH de tinh chinh.'
        'TIEU CHI DAT: sai so vi tri <= 2.0 mm; sai so huong <= 2.0 deg; khong phat sinh alarm. Nhan CHAM DIEM khi xong.'
    };
    ex(1).starter = {};
    ex(2).title = 'BAI 2 - Day diem gap - dat chinh xac';
    ex(2).desc = {
        'MUC TIEU: Lap trinh R1 gap mau tu Bang tai 1 va dat dung vong muc tieu tren Truc A (vong tron vang tren thanh xanh).'
        'GOI Y: mau dung o chan phoi BT1 tai X = 220, Y = -100 mm, dinh nap mau o Z = 49 mm. Vong muc tieu (Truc A o 0 deg) tai X = 220, Y = 190 mm; dat mau khi TCP o Z = 49 mm.'
        'HUT DUOC KHI: lech XY <= 6 mm, lech Z -4..+5 mm so voi dinh nap, dau hut nghieng <= 15 deg. Do lech luc hut se mang theo toi diem dat.'
        'CAC BUOC: (1) PULSE OT#(5), DOUT OT#(3) ON, WAIT IN#(1)=ON T=..; (2) MOVJ diem tiep can, MOVL xuong diem gap, OT#(1) ON, WAIT IN#(2)=ON; (3) nang len, toi tren muc tieu, MOVL xuong, OT#(1) OFF, nang len, ve Home.'
        'CHAM: chay job o PLAY - 1 CYCLE toi END roi nhan CHAM DIEM.'
        'TIEU CHI: toi END khong alarm; mau nam tren Truc A; sai so dat <= 5 mm; do cao tha <= 5 mm; job co WAIT IN#(1).'
    };
    ex(2).starter = {
        '/JOB'; '//NAME BAI2_GAP_DAT'; '//POS'
        ''' Goi y: gap tai X=220 Y=-100 Z=49 | dat tai X=220 Y=190 Z=49 (mm)'
        'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
        '//INST'; 'NOP'
        ''' TODO 1: cap phoi PULSE OT#(5), chay BT1 OT#(3), WAIT IN#(1)=ON T=5.00, tat BT1'
        ''' TODO 2: day diem tiep can + diem gap (MOVJ / MOVL), OT#(1) ON, WAIT IN#(2)=ON T=1.00'
        ''' TODO 3: nang len, toi tren vong muc tieu Truc A, MOVL xuong, OT#(1) OFF, nang len'
        'SETROBOT 1'
        'MOVJ C00000 VJ=50.00'
        'END'};
    ex(3).title = 'BAI 3 - Toi uu thoi gian chu ky';
    ex(3).desc = {
        'MUC TIEU: Giam thoi gian chu ky cua job mau LAB_WORKCELL_AUTO (3 mau: BT1 -> Truc A -> BT2 -> khay) ma van dam bao chat luong.'
        'DIEU KIEN: PLAY - 1 CYCLE, OVR = 100%. Thoi gian tinh bang DONG HO MO PHONG (buoc 20 ms) nen khong phu thuoc toc do may tinh.'
        'GOI Y: tang VJ / V hop ly, ha thap diem tiep can, bo lenh cho thua; xem do thi o tab DU LIEU de tim doan ton thoi gian.'
        sprintf('TIEU CHI: chay toi END khong alarm / va cham; 3 mau vao dung 3 o khay (sai so <= 5 mm, tha <= 5 mm); thoi gian chu ky <= %.1f s (job mau: %.1f s).', lab3Target, lab3Baseline)
    };
    ex(3).starter = {};
    ex(4).title = 'BAI 4 - Xu ly su co cam bien';
    ex(4).desc = {
        'TINH HUONG: cam bien IN#1 (phoi cuoi BT1) bi hong - luon OFF (den I/O ghi "(LOI)"). Job BAI4_SU_CO hien tai se bi treo o lenh WAIT.'
        'MUC TIEU: sua job de phat hien loi: them T= cho WAIT, sau do JUMP *LOI IF IN#(1)=OFF; trong *LOI: tat BT1 (OT#3), bat den canh bao OT#(7), MSG thong bao, roi ket thuc (END) hoac PAUSE.'
        'CHAM: chay job o PLAY - 1 CYCLE (loi cam bien duoc gia lap suot bai), doi robot dung roi nhan CHAM DIEM.'
        'TIEU CHI: khong bi treo (dung bang END / PAUSE trong <= 20 s mo phong); robot khong bat hut OT#(1); OT#(7) duoc bat; BT1 da tat; khong alarm.'
    };
    ex(4).starter = {
        '/JOB'; '//NAME BAI4_SU_CO'; '//POS'
        'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
        'P000=220.0,-100.0,110.0,180.0,0.0,0.0'
        'P001=220.0,-100.0,49.0,180.0,0.0,0.0'
        'P002=220.0,190.0,110.0,180.0,0.0,0.0'
        'P003=220.0,190.0,49.0,180.0,0.0,0.0'
        '//INST'; 'NOP'
        ''' Chuyen mau tu BT1 sang Truc A - CHUA co xu ly loi cam bien'
        'SETROBOT 1'
        'MOVJ C00000 VJ=50.00'
        'PULSE OT#(5)'
        'DOUT OT#(3) ON'
        'WAIT IN#(1)=ON'
        'DOUT OT#(3) OFF'
        'MOVJ P000 VJ=60.00'
        'MOVL P001 V=150.0'
        'DOUT OT#(1) ON'
        'WAIT IN#(2)=ON T=1.00'
        'MOVL P000 V=250.0'
        'MOVJ P002 VJ=60.00'
        'MOVL P003 V=150.0'
        'DOUT OT#(1) OFF'
        'MOVL P002 V=250.0'
        'MOVJ C00000 VJ=50.00'
        'END'};
end

function [C, R] = segSpheres(a, b, r)
    L = norm(b - a);
    n = max(2, ceil(L / (0.8 * r)) + 1);
    s = linspace(0, 1, n)';
    C = a(:)' + s .* (b(:)' - a(:)');
    R = r * ones(n, 1);
end

function d = distPtsToBox(C, mn, mx)
    dx = max(max(mn(1) - C(:, 1), C(:, 1) - mx(1)), 0);
    dy = max(max(mn(2) - C(:, 2), C(:, 2) - mx(2)), 0);
    dz = max(max(mn(3) - C(:, 3), C(:, 3) - mx(3)), 0);
    d = sqrt(dx.^2 + dy.^2 + dz.^2);
end

function V = boxVertices(mn, mx)
    V = [mn(1) mn(2) mn(3); mx(1) mn(2) mn(3); mx(1) mx(2) mn(3); mn(1) mx(2) mn(3); ...
         mn(1) mn(2) mx(3); mx(1) mn(2) mx(3); mx(1) mx(2) mx(3); mn(1) mx(2) mx(3)];
end

function styleDataAxes(a, cSurf, cInk, cInk2) %#ok<INUSD>
    hold(a, 'on');
    grid(a, 'on');
    set(a, 'Color', cSurf, 'XColor', cInk2, 'YColor', cInk2, 'GridColor', cInk2, ...
        'GridAlpha', 0.15, 'Box', 'off', 'FontSize', 9);
end

%% ========================================================================
% TIEN ICH CHUOI / FILE / GIAO DIEN
% ========================================================================
function val = parseNumParam(str, keyName, defaultVal)
    pat = ['\<', keyName, '\s*=\s*([-+]?[\d\.]+)'];
    tok = regexp(str, pat, 'tokens', 'once', 'ignorecase');
    val = defaultVal;
    if ~isempty(tok)
        v = str2double(tok{1});
        if ~isnan(v), val = v; end
    end
end

function str = setNumParam(str, keyName, val)
    pat = ['\<', keyName, '\s*=\s*[-+]?[\d\.]+'];
    rep = sprintf('%s=%.2f', keyName, val);
    if isempty(regexp(str, pat, 'once', 'ignorecase'))
        str = [str, ' ', rep];
    else
        str = regexprep(str, pat, rep, 'once', 'ignorecase');
    end
end

function s = formatVals(v, fmt)
    parts = arrayfun(@(x) sprintf(fmt, x), v, 'UniformOutput', false);
    s = strjoin(parts, ',');
end

function out = onOff(flag, a, b)
    if nargin < 2
        a = 'ON';
        b = 'OFF';
    end
    if flag
        out = a;
    else
        out = b;
    end
end

function setIfChanged(h, prop, val)
    cur = get(h, prop);
    if isa(cur, 'matlab.lang.OnOffSwitchState')
        cur = char(cur);
    end
    if ~isequal(cur, val)
        set(h, prop, val);
    end
end

function writeLinesToFile(filePath, linesCell)
    fid = fopen(filePath, 'w', 'n', 'UTF-8');
    if fid == -1, return; end
    for i = 1:numel(linesCell)
        fprintf(fid, '%s\r\n', linesCell{i});
    end
    fclose(fid);
end

function lines = readLinesFromFile(filePath)
    lines = {};
    try
        txt = fileread(filePath);
    catch
        return;
    end
    if ~isempty(txt) && txt(1) == char(65279)
        txt(1) = [];
    end
    txt = strrep(txt, char(13), '');
    lines = strsplit(txt, char(10))';
    while ~isempty(lines) && isempty(strtrim(lines{end}))
        lines(end) = [];
    end
end

function T = userFrameFromDef(d)
    T = trvec2tform_local(d(1:3) / 1000) * rotz_tform(deg2rad(d(4)));
end

function pSlot = getRackSlotPos(slotIdx)
    idx = max(1, min(slotIdx, 6));
    row = floor((idx-1)/3);
    col = mod(idx-1, 3);
    pSlot = [0.735 + col * 0.045, -0.045 + row * 0.050, 0.022];
end

function h = mkBtn(parent, str, pos, bg, cb, fs)
    if nargin < 6, fs = 8; end
    h = uicontrol('Parent', parent, 'Style', 'pushbutton', 'String', str, ...
        'FontSize', fs, 'FontWeight', 'bold', 'BackgroundColor', bg, 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', pos, 'Callback', cb);
end

function h = mkTxt(parent, str, pos, fg, bg, fs, align)
    h = uicontrol('Parent', parent, 'Style', 'text', 'String', str, ...
        'FontSize', fs, 'FontWeight', 'bold', 'ForegroundColor', fg, 'BackgroundColor', bg, ...
        'HorizontalAlignment', align, 'Units', 'normalized', 'Position', pos);
end

function h = mkEdit(parent, str, pos, cb, fg)
    h = uicontrol('Parent', parent, 'Style', 'edit', 'String', str, 'FontSize', 8, ...
        'BackgroundColor', [0.12 0.14 0.18], 'ForegroundColor', fg, ...
        'Units', 'normalized', 'Position', pos, 'Callback', cb);
end

function h = mkChk(parent, str, pos, val, cb, bg)
    h = uicontrol('Parent', parent, 'Style', 'checkbox', 'String', str, 'Value', double(val), ...
        'FontSize', 8, 'BackgroundColor', bg, 'ForegroundColor', 'w', ...
        'Units', 'normalized', 'Position', pos, 'Callback', cb);
end

%% ========================================================================
% DONG HOC THUAN (FK) CHUAN THEO URDF MOTOMINI (+ TOOL TCP)
% ========================================================================
function [T_links, T_tcp] = forwardKinematicsMotoMINI(qRad, T_world_base, toolM)
    if nargin < 3, toolM = [0 0 0.050]; end
    T0 = T_world_base;
    T1 = T0 * trvec2tform_local([0, 0, 0.103]) * rotz_tform(qRad(1));
    T2 = T1 * trvec2tform_local([0.020, 0, 0]) * roty_tform(qRad(2));
    T3 = T2 * trvec2tform_local([0, 0, 0.165]) * roty_tform(-qRad(3));
    T4 = T3 * trvec2tform_local([0.165, 0, 0]) * rotx_tform(-qRad(4));
    T5 = T4 * roty_tform(-qRad(5));
    T6 = T5 * rotz_tform(qRad(6));
    T_links = {T0, T1, T2, T3, T4, T5, T6};
    T_tool0 = T6 * trvec2tform_local([0, 0, -0.040]) * rotx_tform(pi);
    T_tcp   = T_tool0 * trvec2tform_local(toolM);
end

%% ========================================================================
% DONG HOC NGHICH (IK) 6-DOF: GIAI TICH KHOI TAO + JACOBIAN DLS
% ========================================================================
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

%% ========================================================================
% XAY DUNG KHONG GIAN 3D PHONG THI NGHIEM VA NAP MESH STL MOTOMINI
% ========================================================================
function G = build3DLabScene(ax, meshDir, S)
    lt = findobj(ax, 'Type', 'light');
    if ~isempty(lt)
        G.hLight = lt(1);
    end

    % 1. Ban thi nghiem
    drawBox(ax, [1.40, 1.10, 0.04], [0.42, -0.02, -0.08], 0, [0.82 0.85 0.88], 1.0);
    drawBox(ax, [1.34, 1.04, 0.004], [0.42, -0.02, -0.059], 0, [0.18 0.36 0.42], 1.0);
    legCoords = [-0.22, -0.50; 1.06, -0.50; -0.22, 0.46; 1.06, 0.46];
    for k = 1:4
        drawBox(ax, [0.06, 0.06, 0.42], [legCoords(k,1), legCoords(k,2), -0.31], 0, [0.25 0.27 0.32], 1.0);
    end
    drawCylinder(ax, 0.085, 0.06, [0.0, 0.0, -0.03], [0.22 0.25 0.30], 1.0);
    drawCylinder(ax, 0.085, 0.06, [0.58, 0.14, -0.03], [0.22 0.25 0.30], 1.0);

    % 2. Hai bang tai chu L + chan chan phoi (stopper) tai vi tri cam bien
    drawBox(ax, [0.14, 0.56, 0.06], [0.22, -0.14, -0.03], 0, [0.10 0.52 0.32], 1.0);
    G.hBelt1 = drawBox(ax, [0.11, 0.54, 0.004], [0.22, -0.14, 0.001], 0, [0.18 0.22 0.20], 1.0);
    drawBox(ax, [0.14, 0.60, 0.06], [0.64, 0.26, -0.03], -pi/2, [0.08 0.45 0.55], 1.0);
    G.hBelt2 = drawBox(ax, [0.11, 0.58, 0.004], [0.64, 0.26, 0.001], -pi/2, [0.18 0.22 0.24], 1.0);
    drawBox(ax, [0.13, 0.008, 0.03], [0.22, S.conv1StopY + 0.023, 0.016], 0, [0.85 0.65 0.15], 1.0);
    drawBox(ax, [0.008, 0.13, 0.03], [S.conv2StopX + 0.023, 0.26, 0.016], 0, [0.85 0.65 0.15], 1.0);
    drawCylinder(ax, 0.006, 0.05, [0.30, S.conv1StopY, 0.025], [0.95 0.30 0.30], 1.0);
    drawCylinder(ax, 0.006, 0.05, [S.conv2StopX, 0.34, 0.025], [0.95 0.30 0.30], 1.0);

    % 3. Dia xoay Truc A (EXTA)
    G.hRotary = hgtransform('Parent', ax);
    drawCylinder(G.hRotary, 0.085, 0.05, [0, 0, 0], [0.82 0.84 0.88], 1.0);
    drawBox(G.hRotary, [0.15, 0.012, 0.004], [0, 0, 0.026], 0, [0.90 0.35 0.10], 1.0);
    drawBox(G.hRotary, [0.012, 0.15, 0.004], [0, 0, 0.026], 0, [0.15 0.45 0.85], 1.0);
    % Vong muc tieu dat mau (toa do cuc bo (0, -70) mm -> sau +90 deg toi diem gap cua R2)
    thR = linspace(0, 2*pi, 40);
    line('Parent', G.hRotary, 'XData', 0.020 * cos(thR), 'YData', -0.070 + 0.020 * sin(thR), ...
        'ZData', 0.0285 * ones(size(thR)), 'Color', [1.0 0.85 0.10], 'LineWidth', 2.0);

    % 4a. Khay mau 6 vi tri
    drawBox(ax, [0.16, 0.12, 0.035], [0.78, -0.02, -0.042], 0, [0.18 0.48 0.82], 1.0);
    G.hRackSamples = gobjects(1, 6);
    for idx = 1:6
        p = getRackSlotPos(idx);
        drawCylinder(ax, 0.014, 0.010, [p(1), p(2), -0.022], [0.10 0.22 0.40], 1.0);
        G.hRackSamples(idx) = drawCylinder(ax, 0.012, 0.042, [p(1), p(2), 0.005], [0.95 0.28 0.32], 1.0);
        set(G.hRackSamples(idx), 'Visible', 'off');
    end

    % 4b. May phan tich
    drawBox(ax, [0.20, 0.26, 0.26], [0.99, 0.26, 0.07], 0, [0.90 0.92 0.95], 1.0);
    drawBox(ax, [0.02, 0.16, 0.12], [0.888, 0.26, 0.02], 0, [0.15 0.20 0.25], 1.0);
    G.hAnalyzerScreen = drawBox(ax, [0.01, 0.14, 0.08], [0.888, 0.26, 0.13], 0, [0.10 0.65 0.85], 1.0);

    % 4c. Tu dieu khien YRC1000micro
    drawBox(ax, [0.22, 0.18, 0.24], [-0.12, -0.36, 0.06], 0, [0.12 0.28 0.68], 1.0);
    drawBox(ax, [0.01, 0.14, 0.18], [-0.008, -0.36, 0.06], 0, [0.22 0.24 0.28], 1.0);

    % 4d. Den thap 3 tang
    drawCylinder(ax, 0.012, 0.26, [-0.14, 0.36, 0.07], [0.75 0.75 0.78], 1.0);
    G.hLightGreen = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.22], [0.1 0.95 0.3], 1.0);
    G.hLightYel   = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.265], [0.3 0.25 0.05], 1.0);
    G.hLightRed   = drawCylinder(ax, 0.022, 0.04, [-0.14, 0.36, 0.31], [0.3 0.08 0.08], 1.0);

    % 4e. Vach kinh an toan
    G.hSafetyGlass = hggroup('Parent', ax);
    drawBox(G.hSafetyGlass, [1.36, 0.01, 0.44], [0.42,  0.50, 0.16], 0, [0.65 0.88 0.98], 0.14);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [-0.26, -0.02, 0.16], 0, [0.65 0.88 0.98], 0.14);
    drawBox(G.hSafetyGlass, [0.01, 1.04, 0.44], [1.10, -0.02, 0.16], 0, [0.65 0.88 0.98], 0.14);

    % 4f. Vung giao thoa (Cube Interference) quanh Truc A
    G.hZone = drawBox(ax, S.zoneSize, S.zoneCenter, 0, [1.0 0.60 0.10], 0.07);
    set(G.hZone, 'EdgeColor', [1.0 0.60 0.10], 'EdgeAlpha', 0.7, 'LineStyle', '--');

    % 4g. Hop danh dau vat bi va cham (an khi khong co va cham)
    G.hHitBox = drawBox(ax, [0.01 0.01 0.01], [0 0 0], 0, [1.0 0.15 0.15], 0.35);
    set(G.hHitBox, 'Visible', 'off', 'EdgeColor', [1.0 0.2 0.2], 'EdgeAlpha', 1.0, 'LineWidth', 1.5);

    % 4h. Diem dich cua bai thi nghiem 1 (truc toa do + qua cau vang)
    G.hTarget = hgtransform('Parent', ax, 'Visible', 'off');
    drawCoordFrame(G.hTarget, eye(4), 0.045, 'DICH');
    line('Parent', G.hTarget, 'XData', 0, 'YData', 0, 'ZData', 0, 'Marker', 'o', 'MarkerSize', 9, ...
        'MarkerFaceColor', [1.0 0.85 0.10], 'MarkerEdgeColor', [0.2 0.2 0.2], 'LineStyle', 'none');

    % 5. Phoi mau di dong
    G.hSample = hgtransform('Parent', ax);
    drawCylinder(G.hSample, 0.018, 0.036, [0, 0, 0], [0.95 0.75 0.15], 1.0);
    drawCylinder(G.hSample, 0.012, 0.012, [0, 0, 0.022], [0.92 0.20 0.25], 1.0);

    % 6. Mesh STL MotoMINI cho R1 & R2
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

    % 7. He truc toa do & nhan
    G.hFramesGroup = hggroup('Parent', ax);
    drawCoordFrame(G.hFramesGroup, eye(4), 0.09, 'WORLD');
    G.hUserFrame = hgtransform('Parent', G.hFramesGroup);
    drawCoordFrame(G.hUserFrame, eye(4), 0.08, 'USER#1');
    set(G.hUserFrame, 'Matrix', S.T_world_user1);
    G.hTcpFrameR1 = hgtransform('Parent', G.hFramesGroup);
    G.hTcpFrameR2 = hgtransform('Parent', G.hFramesGroup);
    drawCoordFrame(G.hTcpFrameR1, eye(4), 0.055, 'TCP1');
    drawCoordFrame(G.hTcpFrameR2, eye(4), 0.055, 'TCP2');

    text(ax, 0.0,  0.0,  0.37, 'ROBOT 1 (R1)', 'Color', [0.5 0.85 1], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, 0.58, 0.14, 0.37, 'ROBOT 2 (R2)', 'Color', [1 0.75 0.4], 'FontWeight', 'bold', 'FontSize', 9);
    text(ax, 0.22, 0.26, 0.06, 'Truc A (EXTA)', 'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.78, -0.02, 0.06, 'Khay Mau Lab', 'Color', [0.6 0.9 1], 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.99, 0.26, 0.23, 'May Phan Tich', 'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');
    text(ax, 0.30, S.conv1StopY, 0.07, 'IN#1', 'Color', [1 0.6 0.6], 'FontSize', 7, 'HorizontalAlignment', 'center');
    text(ax, S.conv2StopX, 0.34, 0.07, 'IN#5', 'Color', [1 0.6 0.6], 'FontSize', 7, 'HorizontalAlignment', 'center');

    % 8. Vet TCP, duong day diem (path preview) & diem con tro
    G.hTrailR1 = plot3(ax, nan, nan, nan, '-', 'Color', [0.2 1.0 0.5], 'LineWidth', 1.8);
    G.hTrailR2 = plot3(ax, nan, nan, nan, '-', 'Color', [1.0 0.65 0.2], 'LineWidth', 1.8);
    G.hPathR1 = plot3(ax, nan, nan, nan, '--o', 'Color', [0.35 0.85 1.0], 'LineWidth', 1.0, ...
        'MarkerSize', 4, 'MarkerFaceColor', [0.35 0.85 1.0]);
    G.hPathR2 = plot3(ax, nan, nan, nan, '--o', 'Color', [1.0 0.85 0.35], 'LineWidth', 1.0, ...
        'MarkerSize', 4, 'MarkerFaceColor', [1.0 0.85 0.35]);
    G.hCursorPt = plot3(ax, nan, nan, nan, 'p', 'MarkerSize', 16, ...
        'MarkerFaceColor', [1.0 1.0 0.2], 'MarkerEdgeColor', [0.2 0.2 0.2]);
end

%% ========================================================================
% HINH HOC & MA TRAN BIEN DOI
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
         [x + center(1), y + center(2), repmat(zTop, nSides, 1)]];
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

function f = makeArc3(pA, pB, pC)
    % Cung tron di qua 3 diem A -> B -> C (MOVC). Tra ve [] neu 3 diem thang hang.
    f = [];
    a = pA(:); b = pB(:); c = pC(:);
    ab = b - a;
    ac = c - a;
    n = cross(ab, ac);
    if norm(n) < 1e-9
        return;
    end
    center = a + (cross(n, ab) * dot(ac, ac) + cross(ac, n) * dot(ab, ab)) / (2 * dot(n, n));
    r = norm(a - center);
    e1 = (a - center) / r;
    e2 = cross(n / norm(n), e1);
    angC = atan2(dot(c - center, e2), dot(c - center, e1));
    if angC <= 0
        angC = angC + 2*pi;
    end
    f = @(u) center + r * (cos(u * angC) * e1 + sin(u * angC) * e2);
end
