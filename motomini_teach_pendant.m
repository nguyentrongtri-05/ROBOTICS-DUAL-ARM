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
%
% CAU TRUC MA NGUON (moi ham 1 file, chia theo module trong thu muc src/):
%   src/app         PendantApp (trang thai dung chung), trang thai ban dau, API kiem thu
%   src/ui          Xay dung giao dien, cac tab, cap nhat toan bo man hinh (updateAll)
%   src/status      Thanh trang thai, ALARM, LOG, kiem tra dieu kien (canJog/canEdit)
%   src/controls    E-STOP, SERVO, TEACH/PLAY, chon robot, he toa do, toc do, chu ky
%   src/view3d      Camera 3D bang chuot, tuy chon hien thi
%   src/jog         Jog khop / De-cac / ban phim, ban xoay EXTA
%   src/kinematics  Dong hoc thuan / nghich MotoMINI
%   src/io          Dau ra OT#, dau vao IN#, cua an toan, may phan tich
%   src/world       Bang tai, phoi mau, gap - dat mau
%   src/setup       HOME, TOOL, USER FRAME, reset cell
%   src/job         Job Editor INFORM III, file .JBI, duong day diem 3D
%   src/vars        Bien vi tri C/P, thanh ghi I/B/R
%   src/program     START / HOLD / FWD / BWD, vong lap chay chuong trinh
%   src/interpreter Bo thong dich tung dong lenh INFORM III
%   src/inform      Bien dich & kiem tra cu phap, job mau, mau lenh
%   src/motion      Giai diem dich, noi suy MOVJ/MOVL/MOVC/IMOV
%   src/safety      Va cham robot - robot / moi truong, vung giao thoa
%   src/sim         Dong ho mo phong co dinh & dieu toc thoi gian thuc
%   src/data        Ghi du lieu, xuat CSV, ve do thi
%   src/lab         Bai thi nghiem ao: thiet lap - cham diem - bao cao
%   src/scene       Dung canh 3D phong thi nghiem tu mesh STL
%   src/math        Ma tran bien doi, RPY, truc-goc, cung tron
%   src/util        Tien ich file / chuoi
%   src/help        Tab HUONG DAN cho nguoi moi, tra cuu lenh (nut ? trong tab JOB)
%   Chi tiet: xem src/README.md  |  Huong dan cho sinh vien: HUONG_DAN_SINH_VIEN.md
% =========================================================================

    clc; close all;

    %% 1. DUONG DAN THU MUC BTL, MESH STL & NAP CAC MODULE
    baseDir = fileparts(mfilename('fullpath'));
    if isempty(baseDir)
        baseDir = pwd;
    end
    addpath(genpath(fullfile(baseDir, 'src')));

    app = PendantApp();
    app.baseDir = baseDir;
    app.meshDir = fullfile(baseDir, 'meshes', 'motomini', 'visual');
    app.jbiFileDefault = fullfile(baseDir, 'LAB_WORKCELL_AUTO.JBI');

    %% 2. TRANG THAI HE THONG (xem src/app/createInitialState.m)
    app.S = createInitialState(baseDir, app.jbiFileDefault);

    %% 3. GIAO DIEN TEACH PENDANT + KHONG GIAN 3D
    buildUI(app);

    %% 4. MO HINH 3D PHONG THI NGHIEM VA 2 ROBOT TU STL MESHES
    app.G = build3DLabScene(app.ax, app.meshDir, app.S);
    applyProdParams(app);

    if ~isfile(app.jbiFileDefault)
        writeLinesToFile(app.jbiFileDefault, getDefaultInformProgram());
    end

    refreshJobList(app);
    updateCoordButtons(app);
    updateModeButtons(app);
    updateAll(app);
    logEvent(app, 'He thong khoi dong - Che do TEACH, SERVO ON.');
    showStatus(app, '[READY] San sang. Nguoi moi: mo tab HUONG DAN hoac THI NGHIEM > BAI 0 - Lam quen.', 'ok');

    % Bo dinh thoi mo phong the gioi vat ly (bang tai chay nen)
    app.worldTimer = timer('Name', 'MotoMINI_WorldTimer', 'Period', 0.05, ...
        'ExecutionMode', 'fixedSpacing', 'BusyMode', 'drop', ...
        'TimerFcn', @(src, evt) onWorldTick(app, src, evt));
    start(app.worldTimer);

    % API phuc vu kiem thu tu dong (khong anh huong khi dung giao dien)
    if nargout > 0
        varargout{1} = buildTestApi(app);
    end
end
