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
    S.linJointSpdLimit = 1.0;   % MOVL/MOVC: alarm AL3003 khi 1 khop can > (he so x toc do toi da) - di qua diem ky di

    % Vi tri robot & he toa do theo motomini_workcell.xacro
    S.T_world_r1 = eye(4);
    S.T_world_r2 = trvec2tform_local([0.58, 0.14, 0.0]) * rotz_tform(pi/2);
    S.userFrameDef = [220 0 0 30];                % X, Y, Z (mm), Rz (deg)
    S.T_world_user1 = userFrameFromDef(S.userFrameDef);
    S.ufTeachPts = nan(3, 3);
    S.toolOffsetMM = [0 0 50];                    % TOOL#0: dau hut 50 mm duoi tool0
    S.homeDeg = [0, 15, 25, 0, -10, 0; 0, 15, 25, 0, -10, 0];

    S.qDeg = S.homeDeg;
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
    S.inForce = nan(1, 9);       % IN#1..IN#9 (NaN = tu dong theo cam bien)
    S.xout = false(2, 2);        % OT#9/10 cua TU 1 (hang 1) / TU 2 (hang 2) -> IN#10/11 cua tu kia
    S.lamp = false(1, 2);        % OT#7 den/coi cua tung tu (S.out(7) = OR)
    S.inForceX = nan(2, 2);      % FORCE IN#10/11 cua tung tu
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
    S.pendantVisible = true;   % false = an Teach Pendant, khung 3D chiem toan man hinh
    S.kinPanelVisible = false; % bang DONG HOC (FK / IK / Jacobi / diem ky di) tren khung 3D (nut DONG HOC, phim F3)
    S.kinIK = struct('ok', [], 'q', [], 'T', [], 'rIdx', 0);   % ket qua GIAI IK gan nhat trong bang DONG HOC
    S.pendantHiddenZoom = 1.15; % he so phong to them khi an Pendant (ngoai phan tu dong do khung rong hon)
    S.trail = {zeros(0, 3), zeros(0, 3)};
    S.pathPts = zeros(0, 3);
    S.pathRob = zeros(0, 1);
    S.orbitOn = false;
    S.orbitP0 = [0 0];
    S.orbitV0 = [0 0];
    S.keyJog = false;

    % Phoi mau, bang tai, khay
    % Cac phoi mau dang co tren day chuyen (toi da S.maxSamples), moi phan tu:
    %   pos [x y z] (m), state conv1 | conv2 | r1_grip | r2_grip | free | fallen,
    %   good (nhan ma vach doc duoc), scanned (da qua tram quet ma), no (so thu tu),
    %   grip (tam mau trong he TCP khi dang hut)
    % Hai lan song song (v8): lan 1 = BT1 (doc +Y) -> R1 -> khay A tai tram nap / thung loai 1,
    %                       lan 2 = BT2 (doc +X) -> R2 -> khay B tai tram B / thung loai 2.
    S.conv1FeedY = -0.25;        % vi tri cap phoi (OT#5 TU 1) tren Bang tai 1 (m)
    S.conv2FeedX = 0.40;         % vi tri cap phoi (OT#8 TU 2) tren Bang tai 2 (m)
    S.smp = newSample([0.22, S.conv1FeedY, 0.021], 1, true);
    S.maxSamples = 8;
    S.racks = newRacks();        % khay A (tram nap, R1 xep) & khay B (tram B, R2 xep) - xem newRacks
    S.an = struct('state', 'open', 'pos', 0, 't', 0, 'nDone', 0);
                                 % May PT: open | closing | running | opening; pos 0 = ngan keo ra, 1 = vao
    S.places = {};
    S.conv1StopY = -0.10;
    S.conv2StopX = 0.64;
    S.sampleNo = 1;              % so thu tu phoi mau da cap
    S.ngEvery = 5;               % quy luat: phoi thu 5, 10, 15... bi loi nhan
    S.nextNG = false;            % nut "MAU KE TIEP: LOI NHAN" (tab I/O)
    S.scan = struct('done', {false, false}, 'ok', {false, false});   % ket qua quet gan nhat moi lan (IN#9 khi chan cuoi trong)
    S.scanY = -0.19;             % cong quet ma tren Bang tai 1 (m)
    S.scanX = 0.50;              % cong quet ma tren Bang tai 2 (m)
    S.binCount = 0;              % tong so mau trong 2 thung loai
    S.binN = [0 0];              % so mau trong thung loai 1 (canh R1) / 2 (canh R2)
    S.conv1Speed = 0.30;         % toc do Bang tai 1 (m/s)
    S.conv2Speed = 0.30;         % toc do Bang tai 2 (m/s)
    S.convGap = 0.040;           % khoang cach toi thieu giua 2 phoi tren bang tai (m)
    S.lastWorldTic = tic;

    % An toan
    S.zoneEnable = true;
    S.zoneCenter = [0.27, 0.05, 0.08];   % vung giao thoa quanh tram nap khay A (R1 xep mau, R2 lay khay)
    S.zoneSize = [0.20, 0.18, 0.16];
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
        'blocked', 0, 'targetT', eye(4), 'result', {{}}, 'fwdSteps', 0);
    S.lab3Baseline = 13.0;       % chu ky cap job tuan tu LAB_WORKCELL_SEQ + LAB_SEQ_R2 (OVR 100%, dong ho mo phong; v8 2 lan song song)
    S.lab3Target = 11.0;         % muc tieu bai 3 (~85% job mau; job AUTO dat ~6.8 s)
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
    % Da nhiem PSTART / PWAIT (task con chay song song voi job chinh)
    S.tasks = {};               % cell cac task con (xem startSubTask)
    S.curTask = 0;              % task dang thuc thi: 0 = job chinh, n = SUBn
    S.noBlock = false;          % true khi dang chay task con: lenh can thoi gian tra ve 'op'
    S.pendingOp = [];           % lenh cho vua tao (task con)
    S.opNextPc = 1;
    S.axisOwner = [-1 -1 -1];   % task dang dieu khien R1, R2 (o 3 du phong) (-1 = tu do)
    S.inSubTick = false;
    S.subAccum = 0;             % thoi gian lenh khong chuyen dong cua job chinh chua chia cho task con
    S.subLine = '';
    S.undo = {};
    S.textMode = false;
    S.lineEditAuto = '';
    S.cycleCount = 0;
    S.cycleSimStart = [];
    S.lastCycleTime = 0;
    S.log = {};
    S.vjTeach = 50;
    S.vTeach = 150;
    % Hai tu dieu khien (moi robot 1 YRC1000micro + Teach Pendant rieng, xem src/cab):
    %   app.S chua trang thai cua tu DANG HIEN tren pendant (viewCab); tu kia nam trong
    %   cabStore{k} (cac truong cabFields: job, che do, OVR, bien I/B/R/P...).
    S.viewCab = 1;              % pendant dang cam: 1 = TU 1 (R1), 2 = TU 2 (R2)
    S.curCab = 1;               % tu dang thuc thi lenh (I/O, bien, robot duoc phep)
    S.cellAccum = 0;            % thoi gian mo phong con no khi chi tu kia chay nen (cellTick)
    S.cabStore = {[], initCabStore(S, getBuiltinJob('LAB_R2_AUTO'), 'LAB_R2_AUTO', ...
        fullfile(baseDir, 'LAB_R2_AUTO.JBI'), 2)};
end
